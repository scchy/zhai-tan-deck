extends GutTest


func test_screen_starts_a_visible_paper_doll_fight() -> void:
	var packed: PackedScene = load("res://scenes/combat/combat_screen.tscn") as PackedScene
	var screen: CombatScreen = packed.instantiate() as CombatScreen
	add_child(screen)
	assert_not_null(screen.state)
	assert_eq(screen.state.enemies[0].id, "enemy_paper_doll")
	assert_eq(screen.enemy_name_label.text, "纸扎童子")
	assert_true(screen.turn_label.text.find("1") >= 0)
	assert_eq(screen.intent_label.text, "7")
	assert_true(screen.sha_label.text.find("煞气") >= 0)
	assert_eq(screen.draw_pile_label.text, "牌库 %d" % (StarterEncounter.deck_plan().size() - StarterEncounter.DRAW_PER_TURN))
	assert_eq(screen.state.yang_qi, StarterEncounter.MAX_YANG)
	assert_eq(screen.hand_box.get_child_count(), StarterEncounter.DRAW_PER_TURN)
	var top_id: String = screen.state.deck.hand[0].id
	var cost: int = screen.state.deck.hand[0].yang_cost
	var yang_before: int = screen.state.yang_qi
	assert_true(screen.play_hand_index(0))
	assert_eq(screen.state.yang_qi, yang_before - cost)
	assert_eq(screen.state.deck.discard_pile[screen.state.deck.discard_pile.size() - 1].id, top_id)
	assert_eq(screen.hand_box.get_child_count(), screen.state.deck.hand.size())
	assert_true(screen.log_label.text.find("打出") >= 0)
	assert_true(screen.end_player_turn())
	assert_true(screen.log_label.text.find("纸扎童子") >= 0)
	assert_eq(screen.state.turn_number, 2)
	screen.free()
