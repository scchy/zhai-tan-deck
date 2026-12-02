class_name StarterEncounter
extends RefCounted

## The first playable fight: a fixed starter deck against 纸扎童子.
## UI calls this; the fight itself stays on CombatState.

const PLAYER_HP: int = 48
const MAX_YANG: int = 3
const DRAW_PER_TURN: int = 5
const ENEMY_PATH: String = "res://data/enemies/enemy_paper_doll.json"


static func deck_plan() -> Array[String]:
	var plan: Array[String] = []
	_append_copies(plan, "card_fire_talisman", 4)
	_append_copies(plan, "card_yellow_paper_armor", 3)
	_append_copies(plan, "card_draw_lots", 2)
	_append_copies(plan, "card_burn_incense", 1)
	_append_copies(plan, "card_summon_doll", 1)
	_append_copies(plan, "card_sacrifice_paper", 1)
	_append_copies(plan, "card_invite_wulei", 1)
	return plan


static func build_deck(catalog: CardDB) -> Array[CardData]:
	var deck: Array[CardData] = []
	if catalog == null:
		push_error("StarterEncounter: null card catalog")
		return deck
	var plan: Array[String] = deck_plan()
	for i in plan.size():
		var card_id: String = plan[i]
		var card: CardData = catalog.get_card(card_id)
		if card == null:
			push_error("StarterEncounter: missing card '%s'" % card_id)
			var failed: Array[CardData] = []
			return failed
		deck.append(card)
	return deck


static func load_enemy() -> EnemyData:
	var enemy: EnemyData = JsonLoader.load_enemy(ENEMY_PATH)
	if enemy == null:
		push_error("StarterEncounter: failed to load %s" % ENEMY_PATH)
	return enemy


static func create_state(catalog: CardDB, rng_seed: int = 1) -> CombatState:
	var deck: Array[CardData] = build_deck(catalog)
	if deck.is_empty():
		return null
	var enemy: EnemyData = load_enemy()
	if enemy == null:
		return null
	var roster: Array[EnemyData] = []
	roster.append(enemy)
	var state: CombatState = CombatState.new()
	state.max_yang_qi = MAX_YANG
	state.draw_per_turn = DRAW_PER_TURN
	var started: bool = state.start_combat(PLAYER_HP, deck, roster, rng_seed)
	if not started:
		push_error("StarterEncounter: combat did not start")
		return null
	return state


static func _append_copies(into: Array[String], card_id: String, count: int) -> void:
	var index: int = 0
	while index < count:
		into.append(card_id)
		index += 1
