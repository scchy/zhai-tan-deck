extends GutTest


func test_starter_fight_deals_a_full_deck_to_the_paper_doll() -> void:
	var state: CombatState = _state(1)
	assert_not_null(state)
	assert_eq(state.phase, CombatState.PHASE_PLAYER)
	assert_eq(state.turn_number, 1)
	assert_eq(state.yang_qi, StarterEncounter.MAX_YANG)
	assert_eq(state.player.hp, StarterEncounter.PLAYER_HP)
	assert_eq(state.deck.hand.size(), StarterEncounter.DRAW_PER_TURN)
	assert_eq(state.enemies.size(), 1)
	assert_eq(state.enemies[0].id, "enemy_paper_doll")
	assert_eq(state.enemies[0].display_name, "纸扎童子")
	assert_eq(state.enemies[0].max_hp, 30)
	var ids: Array[String] = _all_ids(state)
	assert_eq(ids.size(), StarterEncounter.deck_plan().size())
	assert_eq(_count(ids, "card_fire_talisman"), 4)
	assert_eq(_count(ids, "card_yellow_paper_armor"), 3)
	assert_eq(_count(ids, "card_invite_wulei"), 1)


func test_opening_card_is_playable_with_starting_yang() -> void:
	var state: CombatState = _state(3)
	var top_id: String = state.deck.hand[0].id
	var cost: int = state.deck.hand[0].yang_cost
	var before_yang: int = state.yang_qi
	assert_true(state.play_card(0, 0))
	assert_eq(state.yang_qi, before_yang - cost)
	assert_eq(state.deck.discard_pile[state.deck.discard_pile.size() - 1].id, top_id)
	assert_eq(state.phase, CombatState.PHASE_PLAYER)


func test_null_catalog_does_not_start() -> void:
	assert_null(StarterEncounter.create_state(null, 1))


func _state(rng_seed: int) -> CombatState:
	var catalog: CardDB = CardDB.new()
	catalog.load_directory("res://data/cards")
	return StarterEncounter.create_state(catalog, rng_seed)


func _all_ids(state: CombatState) -> Array[String]:
	var ids: Array[String] = []
	_take(ids, state.deck.draw_pile)
	_take(ids, state.deck.hand)
	_take(ids, state.deck.discard_pile)
	return ids


func _take(ids: Array[String], pile: Array[CardData]) -> void:
	for i in pile.size():
		var card: CardData = pile[i]
		if card != null:
			ids.append(card.id)


func _count(ids: Array[String], card_id: String) -> int:
	var found: int = 0
	for i in ids.size():
		if ids[i] == card_id:
			found += 1
	return found
