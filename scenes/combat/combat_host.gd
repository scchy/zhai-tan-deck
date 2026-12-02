class_name CombatHost
extends CombatPresenter

## Owns one fight and the short log. Rules stay on CombatState.
## The HTML HUD only sends play / end / restart.

const LOG_LIMIT: int = 3

var state: CombatState = null
var log_lines: Array[String] = []

var _catalog: CardDB = null
var _serial: int = 1


func start_fight(rng_seed: int = 1) -> bool:
	if state != null:
		_unbind(state)
		state = null
	_serial = rng_seed
	state = StarterEncounter.create_state(_cards(), rng_seed)
	if state == null:
		push_error("CombatHost: starter encounter failed")
		_log("战斗未能开始")
		return false
	_bind(state)
	_log("一局小戏开场")
	return true


func play_hand_index(index: int) -> bool:
	if state == null:
		push_error("CombatHost: no combat")
		return false
	return state.play_card(index, 0)


func end_player_turn() -> bool:
	if state == null:
		push_error("CombatHost: no combat")
		return false
	return state.end_turn()


func restart_fight() -> void:
	_serial += 1
	if _serial > 100000:
		_serial = 1
	log_lines.clear()
	start_fight(_serial)


func snapshot() -> Dictionary:
	return CombatViewModel.build(state, log_lines)


func snapshot_json() -> String:
	return JSON.stringify(snapshot())


func apply_command(raw: String) -> void:
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("CombatHost: command is not an object")
		return
	var data: Dictionary = parsed as Dictionary
	var cmd: String = str(data.get("cmd", ""))
	if cmd == "play":
		play_hand_index(int(data.get("index", -1)))
	elif cmd == "end":
		end_player_turn()
	elif cmd == "restart":
		restart_fight()
	else:
		push_error("CombatHost: unknown command '%s'" % cmd)


func _cards() -> CardDB:
	if _catalog != null:
		return _catalog
	var created: CardDB = CardDB.new()
	var loaded: int = created.load_directory("res://data/cards")
	if loaded <= 0:
		push_error("CombatHost: card catalog is empty")
	_catalog = created
	return _catalog


func _bind(next: CombatState) -> void:
	next.card_played.connect(_on_card_played)
	next.card_rejected.connect(_on_card_rejected)
	next.damage_dealt.connect(_on_damage_dealt)
	next.block_gained.connect(_on_block_gained)
	next.status_applied.connect(_on_status_applied)
	next.burn_ticked.connect(_on_burn_ticked)
	next.sha_threshold_reached.connect(_on_sha_threshold)
	next.enemy_acted.connect(_on_enemy_acted)
	next.paper_summoned.connect(_on_paper_summoned)
	next.paper_sacrificed.connect(_on_paper_sacrificed)
	next.deity_invoked.connect(_on_deity_invoked)
	next.combat_ended.connect(_on_combat_ended)


func _unbind(old: CombatState) -> void:
	_disconnect(old.card_played, _on_card_played)
	_disconnect(old.card_rejected, _on_card_rejected)
	_disconnect(old.damage_dealt, _on_damage_dealt)
	_disconnect(old.block_gained, _on_block_gained)
	_disconnect(old.status_applied, _on_status_applied)
	_disconnect(old.burn_ticked, _on_burn_ticked)
	_disconnect(old.sha_threshold_reached, _on_sha_threshold)
	_disconnect(old.enemy_acted, _on_enemy_acted)
	_disconnect(old.paper_summoned, _on_paper_summoned)
	_disconnect(old.paper_sacrificed, _on_paper_sacrificed)
	_disconnect(old.deity_invoked, _on_deity_invoked)
	_disconnect(old.combat_ended, _on_combat_ended)


func _disconnect(bus: Signal, callback: Callable) -> void:
	if bus.is_connected(callback):
		bus.disconnect(callback)


func _on_card_played(card_id: String) -> void:
	_log("打出 %s" % _card_name(card_id))


func _on_card_rejected(card_id: String, reason: String) -> void:
	if reason == CombatState.REJECT_YANG:
		_log("阳气不足，未打出 %s" % _card_name(card_id))
	else:
		_log("未能打出 %s" % _card_name(card_id))


func _on_damage_dealt(target_id: String, _amount: int, hp_loss: int, _source_id: String) -> void:
	var actor_name: String = _actor_name(target_id)
	if hp_loss <= 0:
		_log("%s 的护体挡下了攻势" % actor_name)
	else:
		_log("%s 受到 %d 点伤害" % [actor_name, hp_loss])


func _on_block_gained(target_id: String, amount: int) -> void:
	_log("%s 获得 %d 点护体" % [_actor_name(target_id), amount])


func _on_status_applied(target_id: String, status_id: String, stacks: int, _total: int) -> void:
	_log("%s 附上%s %d" % [_actor_name(target_id), CardText.status_name(status_id), stacks])


func _on_burn_ticked(target_id: String, amount: int) -> void:
	_log("%s 被灼烧灼去 %d 点" % [_actor_name(target_id), amount])


func _on_sha_threshold(threshold: int, current: int) -> void:
	_log("煞气触及 %d（当前 %d）" % [threshold, current])


func _on_enemy_acted(enemy_id: String, intent: String) -> void:
	var actor_name: String = _actor_name(enemy_id)
	if intent == EnemyData.INTENT_ATTACK:
		_log("%s 发起攻击" % actor_name)
	elif intent == EnemyData.INTENT_DEFEND:
		_log("%s 架起护体" % actor_name)
	else:
		_log("%s 行动 %s" % [actor_name, intent])


func _on_paper_summoned(_paper_id: String) -> void:
	_log("召来一个纸人")


func _on_paper_sacrificed(_paper_id: String, count: int) -> void:
	_log("焚去纸人 %d" % count)


func _on_deity_invoked(deity_id: String) -> void:
	_log("请到%s" % CardText.deity_name(deity_id))


func _on_combat_ended(victory: bool) -> void:
	if victory:
		_log("纸人散了")
	else:
		_log("阳气散尽")


func _card_name(card_id: String) -> String:
	var catalog: CardDB = _cards()
	if catalog.has_card(card_id):
		var card: CardData = catalog.get_card(card_id)
		if card != null:
			return card.card_name
	return card_id


func _actor_name(actor_id: String) -> String:
	if state == null:
		return actor_id
	if state.player != null and actor_id == state.player.id:
		return state.player.display_name
	for i in state.enemies.size():
		var enemy: Combatant = state.enemies[i]
		if enemy.id == actor_id:
			return enemy.display_name
	return actor_id


func _log(line: String) -> void:
	log_lines.append(line)
	while log_lines.size() > LOG_LIMIT:
		log_lines.remove_at(0)
