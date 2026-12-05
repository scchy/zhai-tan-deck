class_name RunSession
extends CombatPresenter

## One short run on a hand-authored road: fights, one shop, then the lane's end.
## CombatState still resolves every card. Choosing a reward returns to the map.

const LOG_LIMIT: int = 3
const OFFER_COUNT: int = 3
const SHOP_COUNT: int = 3
const REMOVE_COST: int = 10
const PRICE_BASE: int = 8
const PRICE_STEP: int = 6
const ACT_PATH: String = "res://data/run/act_lane.json"

const PHASE_MAP: String = "map"
const PHASE_SHOP: String = "shop"
const PHASE_EVENT: String = "event"
const PHASE_FIGHT: String = "fight"
const PHASE_REWARD: String = "reward"
const PHASE_DONE: String = "done"

var state: CombatState = null
var log_lines: Array[String] = []
var deck_ids: Array[String] = []
var incense: int = 0
var player_hp: int = 0
var run_phase: String = PHASE_MAP
var run_result: String = ""
var offers: Array[CardData] = []
var wares: Array[CardData] = []

var _road: RoadAct = null
var _catalog: CardDB = null
var _serial: int = 1
var _current_id: String = ""
var _cleared: Array[String] = []
var _fights_done: int = 0
var _sold: Array[bool] = []
var _removed_here: bool = false
var _pending_statuses: Array[Dictionary] = []


func start_fight(rng_seed: int = 1) -> bool:
	_serial = rng_seed
	if _serial <= 0:
		_serial = 1
	var loaded: RoadAct = RoadAct.new()
	if not loaded.load_from_path(ACT_PATH):
		push_error("RunSession: road did not load")
		return false
	_road = loaded
	deck_ids = StarterEncounter.deck_plan()
	incense = _road.incense_start
	player_hp = StarterEncounter.PLAYER_HP
	_current_id = _road.start_id()
	_cleared = []
	_fights_done = 0
	_pending_statuses = []
	run_result = ""
	offers = []
	wares = []
	_sold = []
	_removed_here = false
	log_lines.clear()
	if state != null:
		_unbind(state)
		state = null
	if _current_id.is_empty():
		push_error("RunSession: road has no start")
		return false
	run_phase = PHASE_MAP
	_log("站在%s口" % _road.road_name)
	return true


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
	_return_to_map()
	_log("收了符，回到巷中")
	return true


func travel(index: int) -> bool:
	if run_phase != PHASE_MAP:
		push_error("RunSession: cannot choose a road now")
		return false
	var open_nodes: Array[Dictionary] = _open_nodes()
	if index < 0 or index >= open_nodes.size():
		push_error("RunSession: road index %d is out of range" % index)
		return false
	var node: Dictionary = open_nodes[index]
	var kind: String = str(node["kind"])
	_step_to(str(node["id"]))
	if kind == RoadAct.KIND_COMBAT:
		return _begin_encounter(str(node["enemy"]), str(node["name"]))
	if kind == RoadAct.KIND_SHOP:
		return _open_shop(str(node["name"]))
	if kind == RoadAct.KIND_EVENT:
		return _open_event(str(node["name"]))
	if kind == RoadAct.KIND_END:
		if not _cleared.has(_current_id):
			_cleared.append(_current_id)
		run_phase = PHASE_DONE
		run_result = "victory"
		_log("出了这条巷")
		return true
	push_error("RunSession: cannot enter node kind '%s'" % kind)
	return false


func buy_ware(index: int) -> bool:
	if run_phase != PHASE_SHOP:
		push_error("RunSession: there is no shop open")
		return false
	if index < 0 or index >= wares.size():
		push_error("RunSession: ware index %d is out of range" % index)
		return false
	if index < _sold.size() and _sold[index]:
		push_error("RunSession: that talisman is already bought")
		return false
	var card: CardData = wares[index]
	if card == null:
		push_error("RunSession: ware is missing")
		return false
	var price: int = card_price(card)
	if incense < price:
		push_error("RunSession: not enough 香火")
		return false
	incense -= price
	deck_ids.append(card.id)
	_sold[index] = true
	_log("请到 %s" % card.card_name)
	return true


func remove_deck_card(index: int) -> bool:
	if run_phase != PHASE_SHOP:
		push_error("RunSession: there is no shop open")
		return false
	if _removed_here:
		push_error("RunSession: a card was already taken out here")
		return false
	if incense < REMOVE_COST:
		push_error("RunSession: not enough 香火 to remove a card")
		return false
	if index < 0 or index >= deck_ids.size():
		push_error("RunSession: deck index %d is out of range" % index)
		return false
	if deck_ids.size() <= 1:
		push_error("RunSession: the deck must keep one card")
		return false
	incense -= REMOVE_COST
	deck_ids.remove_at(index)
	_removed_here = true
	_log("从牌组抽走一张")
	return true


func pick_choice(index: int) -> bool:
	if run_phase != PHASE_EVENT:
		push_error("RunSession: there is no event open")
		return false
	var here: RoadEvent = _current_event()
	if here == null:
		return false
	if index < 0 or index >= here.choices.size():
		push_error("RunSession: choice index %d is out of range" % index)
		return false
	var choice: Dictionary = here.choices[index]
	var effects: Array = choice["effects"]
	if not _effects_ok(effects):
		push_error("RunSession: that choice cannot be taken")
		return false
	var fight_path: String = ""
	var finishing: bool = false
	for i in effects.size():
		var effect: Dictionary = effects[i]
		var effect_type: String = str(effect["type"])
		if effect_type == RoadEvent.EFFECT_FIGHT:
			fight_path = str(effect["enemy"])
			continue
		if effect_type == RoadEvent.EFFECT_FINISH:
			finishing = true
			continue
		if not _apply_effect(effect):
			return false
		if player_hp <= 0:
			player_hp = 0
			run_phase = PHASE_DONE
			run_result = "defeat"
			_log("阳气散尽")
			return true
	if not fight_path.is_empty():
		return _begin_encounter(fight_path, str(_road.node(_current_id)["name"]))
	if finishing:
		if not _cleared.has(_current_id):
			_cleared.append(_current_id)
		run_phase = PHASE_DONE
		run_result = "victory"
		_log("出了这条巷")
		return true
	_return_to_map()
	_log("离开%s" % here.title)
	return true


func leave_shop() -> bool:
	if run_phase != PHASE_SHOP:
		push_error("RunSession: there is no shop to leave")
		return false
	wares = []
	_sold = []
	_return_to_map()
	_log("离开香烛铺")
	return true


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
	elif cmd == "travel":
		travel(int(data.get("index", -1)))
	elif cmd == "buy":
		buy_ware(int(data.get("index", -1)))
	elif cmd == "remove":
		remove_deck_card(int(data.get("index", -1)))
	elif cmd == "leave":
		leave_shop()
	elif cmd == "pick":
		pick_choice(int(data.get("index", -1)))
	else:
		push_error("RunSession: unknown command '%s'" % cmd)


func snapshot() -> Dictionary:
	var snap: Dictionary = {}
	if state == null:
		snap = _blank_fight()
	else:
		snap = CombatViewModel.build(state, log_lines)
	snap["runPhase"] = run_phase
	snap["incense"] = incense
	snap["playerHp"] = player_hp
	snap["playerMaxHp"] = StarterEncounter.PLAYER_HP
	snap["roadName"] = ""
	if _road != null:
		snap["roadName"] = _road.road_name
	snap["deckSize"] = deck_ids.size()
	var showing_fight: bool = run_phase == PHASE_FIGHT or run_phase == PHASE_REWARD
	snap["encounter"] = _fights_done + (1 if showing_fight else 0)
	snap["encounterCount"] = _combat_count()
	snap["offers"] = _offer_views()
	snap["map"] = _map_view()
	snap["shop"] = _shop_view()
	snap["event"] = _event_view()
	if run_phase == PHASE_REWARD or run_phase == PHASE_MAP or run_phase == PHASE_SHOP or run_phase == PHASE_EVENT:
		snap["result"] = ""
	elif run_phase == PHASE_DONE:
		snap["result"] = run_result
	return snap


func snapshot_json() -> String:
	return JSON.stringify(snapshot())


static func card_price(card: CardData) -> int:
	if card == null:
		return PRICE_BASE
	return PRICE_BASE + card.yang_cost * PRICE_STEP


func _return_to_map() -> void:
	if not _current_id.is_empty() and not _cleared.has(_current_id):
		_cleared.append(_current_id)
	run_phase = PHASE_MAP


func _step_to(node_id: String) -> void:
	if not _current_id.is_empty() and _current_id != node_id and not _cleared.has(_current_id):
		_cleared.append(_current_id)
	_current_id = node_id


func _open_nodes() -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	if _road == null or _current_id.is_empty():
		return found
	var current: Dictionary = _road.node(_current_id)
	if current.is_empty():
		return found
	var next_ids: Array = current["next"]
	for i in next_ids.size():
		var next_id: String = str(next_ids[i])
		if _cleared.has(next_id):
			continue
		var node: Dictionary = _road.node(next_id)
		if not node.is_empty():
			found.append(node)
	return found


func _begin_encounter(enemy_path: String, place_name: String) -> bool:
	var enemy: EnemyData = JsonLoader.load_enemy(enemy_path)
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
	var started: bool = next.start_combat(StarterEncounter.PLAYER_HP, deck, roster, _serial + _fights_done)
	if not started:
		push_error("RunSession: encounter did not start")
		return false
	if state != null:
		_unbind(state)
	state = next
	_bind(state)
	if player_hp > state.player.max_hp:
		player_hp = state.player.max_hp
	state.player.hp = player_hp
	run_phase = PHASE_FIGHT
	run_result = ""
	log_lines.clear()
	_log("%s · %s" % [place_name, enemy.display_name])
	_apply_pending_statuses()
	return true


func _open_event(place_name: String) -> bool:
	if _current_event() == null:
		return false
	run_phase = PHASE_EVENT
	log_lines.clear()
	_log("遇见%s" % place_name)
	return true


func _current_event() -> RoadEvent:
	if _road == null:
		push_error("RunSession: no road")
		return null
	return _road.event_for(_current_id)


func _effects_ok(effects: Array) -> bool:
	var incense_left: int = incense
	var deck_left: int = deck_ids.size()
	for i in effects.size():
		var effect: Dictionary = effects[i]
		var effect_type: String = str(effect["type"])
		if effect_type == RoadEvent.EFFECT_INCENSE:
			incense_left += int(effect["value"])
			if incense_left < 0:
				return false
		elif effect_type == RoadEvent.EFFECT_REMOVE:
			deck_left -= int(effect["value"])
			if deck_left < 1:
				return false
		elif effect_type == RoadEvent.EFFECT_ADD or effect_type == RoadEvent.EFFECT_TRANSFORM:
			if _cards().get_card(str(effect["card"])) == null:
				return false
			if effect_type == RoadEvent.EFFECT_TRANSFORM and deck_left < 1:
				return false
		elif effect_type == RoadEvent.EFFECT_FIGHT:
			if JsonLoader.load_enemy(str(effect["enemy"])) == null:
				return false
	return true


func _apply_effect(effect: Dictionary) -> bool:
	var effect_type: String = str(effect["type"])
	if effect_type == RoadEvent.EFFECT_INCENSE:
		incense += int(effect["value"])
		if incense < 0:
			incense = 0
		_log("香火 %d" % incense)
		return true
	if effect_type == RoadEvent.EFFECT_HEAL:
		var before: int = player_hp
		player_hp += int(effect["value"])
		if player_hp > StarterEncounter.PLAYER_HP:
			player_hp = StarterEncounter.PLAYER_HP
		_log("气血 %d" % player_hp)
		if player_hp == before:
			_log("气血已满")
		return true
	if effect_type == RoadEvent.EFFECT_DAMAGE:
		player_hp -= int(effect["value"])
		if player_hp < 0:
			player_hp = 0
		_log("磕伤，气血 %d" % player_hp)
		return true
	if effect_type == RoadEvent.EFFECT_ADD:
		var added: CardData = _cards().get_card(str(effect["card"]))
		if added == null:
			push_error("RunSession: event card is missing")
			return false
		deck_ids.append(added.id)
		_log("牌组添了 %s" % added.card_name)
		return true
	if effect_type == RoadEvent.EFFECT_REMOVE:
		var count: int = int(effect["value"])
		var removed: int = 0
		while removed < count:
			if deck_ids.size() <= 1:
				push_error("RunSession: the deck must keep one card")
				return false
			deck_ids.remove_at(deck_ids.size() - 1)
			removed += 1
		_log("从牌组抽走 %d 张" % removed)
		return true
	if effect_type == RoadEvent.EFFECT_TRANSFORM:
		var swapped: CardData = _cards().get_card(str(effect["card"]))
		if swapped == null or deck_ids.is_empty():
			push_error("RunSession: cannot transform the deck")
			return false
		deck_ids[0] = swapped.id
		_log("顶上的一张换成 %s" % swapped.card_name)
		return true
	if effect_type == RoadEvent.EFFECT_STATUS:
		var pending: Dictionary = {}
		pending["status"] = str(effect["status"])
		pending["value"] = int(effect["value"])
		_pending_statuses.append(pending)
		_log("下一场附上%s %d" % [CardText.status_name(str(effect["status"])), int(effect["value"])])
		return true
	push_error("RunSession: cannot apply effect '%s'" % effect_type)
	return false


func _apply_pending_statuses() -> void:
	if state == null or state.player == null:
		return
	for i in _pending_statuses.size():
		var pending: Dictionary = _pending_statuses[i]
		state.apply_status(state.player, str(pending["status"]), int(pending["value"]))
	_pending_statuses = []


func _event_view() -> Dictionary:
	var body: Dictionary = {}
	body["title"] = ""
	body["text"] = ""
	body["choices"] = []
	if run_phase != PHASE_EVENT:
		return body
	var here: RoadEvent = _current_event()
	if here == null:
		return body
	body["title"] = here.title
	body["text"] = here.body
	var views: Array = []
	for i in here.choices.size():
		var choice: Dictionary = here.choices[i]
		var view: Dictionary = {}
		view["index"] = i
		view["label"] = str(choice["label"])
		view["text"] = str(choice["text"])
		view["affordable"] = _effects_ok(choice["effects"])
		views.append(view)
	body["choices"] = views
	return body


func _open_shop(place_name: String) -> bool:
	_roll_wares()
	_removed_here = false
	run_phase = PHASE_SHOP
	log_lines.clear()
	_log("进了%s" % place_name)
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
	var rolled: Array[CardData] = _roll_cards(OFFER_COUNT, 17)
	for i in rolled.size():
		offers.append(rolled[i])


func _roll_wares() -> void:
	wares = []
	_sold = []
	var rolled: Array[CardData] = _roll_cards(SHOP_COUNT, 31)
	for i in rolled.size():
		wares.append(rolled[i])
		_sold.append(false)


func _roll_cards(count: int, salt: int) -> Array[CardData]:
	var picked: Array[CardData] = []
	var catalog: CardDB = _cards()
	var pool: Array[String] = catalog.card_ids()
	if pool.size() < count:
		push_error("RunSession: not enough cards to offer")
		return picked
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = _serial * salt + _fights_done
	var cursor: int = pool.size() - 1
	while cursor > 0:
		var swap_index: int = rng.randi_range(0, cursor)
		var tmp: String = pool[cursor]
		pool[cursor] = pool[swap_index]
		pool[swap_index] = tmp
		cursor -= 1
	var index: int = 0
	while index < count:
		var card: CardData = catalog.get_card(pool[index])
		if card != null:
			picked.append(card)
		index += 1
	return picked


func _offer_views() -> Array:
	var views: Array = []
	for i in offers.size():
		views.append(CombatViewModel.card_view(offers[i], i, true))
	return views


func _map_view() -> Dictionary:
	var body: Dictionary = {}
	var node_views: Array = []
	var edge_views: Array = []
	body["nodes"] = node_views
	body["edges"] = edge_views
	if _road == null:
		return body
	var open_ids: Dictionary = {}
	var open_nodes: Array[Dictionary] = _open_nodes()
	for i in open_nodes.size():
		open_ids[str(open_nodes[i]["id"])] = i + 1
	for i in _road.order.size():
		var node: Dictionary = _road.node(_road.order[i])
		var node_id: String = str(node["id"])
		var view: Dictionary = {}
		view["id"] = node_id
		view["name"] = str(node["name"])
		view["kind"] = str(node["kind"])
		view["column"] = int(node["column"])
		view["row"] = int(node["row"])
		view["incense"] = int(node["incense"])
		view["enemyName"] = str(node["enemyName"])
		view["key"] = int(open_ids.get(node_id, 0))
		view["state"] = _node_state(node_id, open_ids.has(node_id))
		node_views.append(view)
		var next_ids: Array = node["next"]
		for n in next_ids.size():
			var edge: Dictionary = {}
			edge["from"] = node_id
			edge["to"] = str(next_ids[n])
			edge_views.append(edge)
	body["nodes"] = node_views
	body["edges"] = edge_views
	return body


func _node_state(node_id: String, is_open: bool) -> String:
	if is_open and run_phase == PHASE_MAP:
		return "open"
	if node_id == _current_id and (run_phase == PHASE_MAP or run_phase == PHASE_DONE):
		return "current"
	if _cleared.has(node_id):
		return "cleared"
	if node_id == _current_id:
		return "current"
	return "locked"


func _shop_view() -> Dictionary:
	var body: Dictionary = {}
	body["title"] = ""
	body["removeCost"] = REMOVE_COST
	body["removed"] = _removed_here
	body["wares"] = []
	body["deck"] = []
	if run_phase != PHASE_SHOP or _road == null:
		return body
	var here: Dictionary = _road.node(_current_id)
	body["title"] = str(here.get("name", ""))
	var views: Array = []
	for i in wares.size():
		var card: CardData = wares[i]
		var sold: bool = i < _sold.size() and _sold[i]
		var price: int = card_price(card)
		var affordable: bool = (not sold) and incense >= price
		var view: Dictionary = CombatViewModel.card_view(card, i, affordable)
		view["price"] = price
		view["sold"] = sold
		views.append(view)
	body["wares"] = views
	var deck_views: Array = []
	var catalog: CardDB = _cards()
	for i in deck_ids.size():
		var deck_card: CardData = catalog.get_card(deck_ids[i])
		var can_remove: bool = (not _removed_here) and incense >= REMOVE_COST and deck_ids.size() > 1
		deck_views.append(CombatViewModel.card_view(deck_card, i, can_remove))
	body["deck"] = deck_views
	return body


func _combat_count() -> int:
	if _road == null:
		return 0
	var count: int = 0
	for i in _road.order.size():
		var node: Dictionary = _road.node(_road.order[i])
		if str(node["kind"]) == RoadAct.KIND_COMBAT:
			count += 1
	return count


func _blank_fight() -> Dictionary:
	var snap: Dictionary = {}
	snap["preview"] = false
	snap["turn"] = 0
	snap["phase"] = ""
	snap["log"] = _copy_log()
	snap["result"] = ""
	snap["drawCount"] = 0
	snap["discardCount"] = 0
	snap["player"] = {}
	snap["enemy"] = {}
	snap["hand"] = []
	return snap


func _copy_log() -> Array:
	var copy: Array = []
	for i in log_lines.size():
		copy.append(log_lines[i])
	return copy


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
	if state != null and state.player != null:
		player_hp = state.player.hp
	if victory:
		var here: Dictionary = {}
		if _road != null:
			here = _road.node(_current_id)
		var gained: int = 0
		if not here.is_empty():
			gained = int(here["incense"])
		incense += gained
		_fights_done += 1
		run_phase = PHASE_REWARD
		_roll_offers()
		_log("这一场赢了，得香火 %d" % gained)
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
