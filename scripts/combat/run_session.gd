class_name RunSession
extends CombatPresenter

## Two-fight run: 纸扎童子, one card reward, then 石敢当.
## CombatState still resolves every card. This only orders the encounters.

const LOG_LIMIT: int = 3
const OFFER_COUNT: int = 3
const PHASE_FIGHT: String = "fight"
const PHASE_REWARD: String = "reward"
const PHASE_DONE: String = "done"

const ENCOUNTERS: Array[String] = [
	"res://data/enemies/enemy_paper_doll.json",
	"res://data/enemies/enemy_shigandang.json",
]

var state: CombatState = null
var log_lines: Array[String] = []
var deck_ids: Array[String] = []
var encounter_index: int = 0
var run_phase: String = PHASE_FIGHT
var run_result: String = ""
var offers: Array[CardData] = []

var _catalog: CardDB = null
var _serial: int = 1


func start_fight(rng_seed: int = 1) -> bool:
	_serial = rng_seed
	if _serial <= 0:
		_serial = 1
	deck_ids = StarterEncounter.deck_plan()
	encounter_index = 0
	run_result = ""
	offers = []
	log_lines.clear()
	return _begin_encounter()


func restart_fight() -> void:
	start_fight(_serial + 1)


func play_hand_index(index: int) -> bool:
	if run_phase != PHASE_FIGHT or state == null:
		push_error("RunSession: cannot play a card now")
		return false
	return state.play_card(index, 0)


func end_player_turn() -> bool:
	if run_phase != PHASE_FIGHT or state == null:
		push_error("RunSession: cannot end the turn now")
		return false
	return state.end_turn()


func choose_reward(index: int) -> bool:
	if run_phase != PHASE_REWARD:
		push_error("RunSession: there is no reward to take")
		return false
	if index < 0 or index >= offers.size():
		push_error("RunSession: reward index %d is out of range" % index)
		return false
	var picked: CardData = offers[index]
	if picked == null or picked.id.is_empty():
		push_error("RunSession: reward card is missing")
		return false
	deck_ids.append(picked.id)
	offers = []
	encounter_index += 1
	return _begin_encounter()


func apply_command(raw: String) -> void:
	var parsed: Variant = JSON.parse_string(raw)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("RunSession: command is not an object")
		return
	var data: Dictionary = parsed as Dictionary
	var cmd: String = str(data.get("cmd", ""))
	if cmd == "play":
		play_hand_index(int(data.get("index", -1)))
	elif cmd == "end":
		end_player_turn()
	elif cmd == "restart":
		restart_fight()
	elif cmd == "choose":
		choose_reward(int(data.get("index", -1)))
	else:
		push_error("RunSession: unknown command '%s'" % cmd)


func snapshot() -> Dictionary:
	var snap: Dictionary = CombatViewModel.build(state, log_lines)
	snap["runPhase"] = run_phase
	snap["encounter"] = encounter_index + 1
	snap["encounterCount"] = ENCOUNTERS.size()
	snap["deckSize"] = deck_ids.size()
	snap["offers"] = _offer_views()
	if run_phase == PHASE_REWARD:
		snap["result"] = ""
	elif run_phase == PHASE_DONE:
		snap["result"] = run_result
	return snap


func snapshot_json() -> String:
	return JSON.stringify(snapshot())


func _begin_encounter() -> bool:
	if encounter_index < 0 or encounter_index >= ENCOUNTERS.size():
		push_error("RunSession: encounter %d is out of range" % encounter_index)
		return false
	var enemy: EnemyData = JsonLoader.load_enemy(ENCOUNTERS[encounter_index])
	if enemy == null:
		return false
	var deck: Array[CardData] = _resolve_deck()
	if deck.is_empty():
		return false
	var roster: Array[EnemyData] = []
	roster.append(enemy)
	var next: CombatState = CombatState.new()
	next.max_yang_qi = StarterEncounter.MAX_YANG
	next.draw_per_turn = StarterEncounter.DRAW_PER_TURN
	var started: bool = next.start_combat(StarterEncounter.PLAYER_HP, deck, roster, _serial + encounter_index)
	if not started:
		push_error("RunSession: encounter did not start")
		return false
	if state != null:
		_unbind(state)
	state = next
	_bind(state)
	run_phase = PHASE_FIGHT
	run_result = ""
	log_lines.clear()
	_log("第 %d 场 %s" % [encounter_index + 1, enemy.display_name])
	return true


func _resolve_deck() -> Array[CardData]:
	var deck: Array[CardData] = []
	var catalog: CardDB = _cards()
	for i in deck_ids.size():
		var card: CardData = catalog.get_card(deck_ids[i])
		if card == null:
			push_error("RunSession: missing card '%s'" % deck_ids[i])
			var failed: Array[CardData] = []
			return failed
		deck.append(card)
	return deck


func _roll_offers() -> void:
	offers = []
	var catalog: CardDB = _cards()
	var pool: Array[String] = catalog.card_ids()
	if pool.size() < OFFER_COUNT:
		push_error("RunSession: not enough cards to offer a reward")
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _serial * 17 + encounter_index
	var cursor: int = pool.size() - 1
	while cursor > 0:
		var swap_index: int = rng.randi_range(0, cursor)
		var tmp: String = pool[cursor]
		pool[cursor] = pool[swap_index]
		pool[swap_index] = tmp
		cursor -= 1
	var picked: int = 0
	while picked < OFFER_COUNT:
		var card: CardData = catalog.get_card(pool[picked])
		if card != null:
			offers.append(card)
		picked += 1


func _offer_views() -> Array:
	var views: Array = []
	for i in offers.size():
		views.append(CombatViewModel.card_view(offers[i], i, true))
	return views


func _cards() -> CardDB:
	if _catalog != null:
		return _catalog
	var created: CardDB = CardDB.new()
	var loaded: int = created.load_directory("res://data/cards")
	if loaded <= 0:
		push_error("RunSession: card catalog is empty")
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


func _on_combat_ended(victory: bool) -> void:
	if victory:
		if encounter_index >= ENCOUNTERS.size() - 1:
			run_phase = PHASE_DONE
			run_result = "victory"
			_log("这一路走完了")
			return
		run_phase = PHASE_REWARD
		_roll_offers()
		_log("这一场赢了，择一纸符")
		return
	run_phase = PHASE_DONE
	run_result = "defeat"
	_log("阳气散尽")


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


func _card_name(card_id: String) -> String:
	var card: CardData = _cards().get_card(card_id)
	if card == null:
		return card_id
	return card.card_name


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
