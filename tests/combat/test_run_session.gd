extends GutTest


func test_winning_the_doll_opens_a_three_card_reward() -> void:
	var run: RunSession = RunSession.new()
	assert_true(run.start_fight(1))
	assert_eq(run.run_phase, RunSession.PHASE_FIGHT)
	assert_eq(run.deck_ids.size(), StarterEncounter.deck_plan().size())
	assert_eq(str((run.snapshot()["enemy"] as Dictionary)["name"]), "纸扎童子")
	_defeat_current_enemy(run)
	var snap: Dictionary = run.snapshot()
	assert_eq(str(snap["runPhase"]), RunSession.PHASE_REWARD)
	assert_eq(str(snap["result"]), "")
	var offers: Array = snap["offers"]
	assert_eq(offers.size(), RunSession.OFFER_COUNT)
	var seen: Dictionary = {}
	for i in offers.size():
		var offer: Dictionary = offers[i]
		assert_false(str(offer["name"]).is_empty())
		assert_false(str(offer["rules"]).is_empty())
		seen[str(offer["id"])] = true
	assert_eq(seen.size(), RunSession.OFFER_COUNT)


func test_chosen_card_enters_the_second_encounter() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	_defeat_current_enemy(run)
	var offer_id: String = str((run.snapshot()["offers"] as Array)[0]["id"])
	var before: int = run.deck_ids.size()
	assert_true(run.choose_reward(0))
	assert_eq(run.deck_ids.size(), before + 1)
	assert_eq(run.deck_ids[run.deck_ids.size() - 1], offer_id)
	assert_eq(run.run_phase, RunSession.PHASE_FIGHT)
	var snap: Dictionary = run.snapshot()
	var enemy: Dictionary = snap["enemy"]
	assert_eq(str(enemy["id"]), "enemy_shigandang")
	assert_eq(str(enemy["name"]), "石敢当")
	assert_eq(str(enemy["intent"]), "defend")
	assert_eq(int(enemy["intentValue"]), 8)
	assert_eq(int(enemy["maxHp"]), 46)
	assert_ne(int(enemy["maxHp"]), 30)
	assert_eq(int(snap["encounter"]), 2)
	assert_eq(int(snap["deckSize"]), before + 1)
	assert_true(run.play_hand_index(0))
	_defeat_current_enemy(run)
	snap = run.snapshot()
	assert_eq(str(snap["runPhase"]), RunSession.PHASE_DONE)
	assert_eq(str(snap["result"]), "victory")


func test_defeat_ends_the_run_before_the_second_fight() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	run.state.player.hp = 0
	assert_true(run.end_player_turn())
	var snap: Dictionary = run.snapshot()
	assert_eq(str(snap["runPhase"]), RunSession.PHASE_DONE)
	assert_eq(str(snap["result"]), "defeat")
	assert_eq((snap["offers"] as Array).size(), 0)
	assert_eq(str((snap["enemy"] as Dictionary)["id"]), "enemy_paper_doll")
	assert_false(run.choose_reward(0))


func test_restart_returns_to_the_first_fight() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	_defeat_current_enemy(run)
	assert_true(run.choose_reward(0))
	run.restart_fight()
	var snap: Dictionary = run.snapshot()
	assert_eq(str(snap["runPhase"]), RunSession.PHASE_FIGHT)
	assert_eq(str((snap["enemy"] as Dictionary)["name"]), "纸扎童子")
	assert_eq(int(snap["deckSize"]), StarterEncounter.deck_plan().size())
	assert_eq(int(snap["encounter"]), 1)


func test_reward_command_rejects_a_bad_index() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	_defeat_current_enemy(run)
	run.apply_command("{\"cmd\":\"choose\",\"index\":9}")
	assert_eq(run.run_phase, RunSession.PHASE_REWARD)
	run.apply_command("{\"cmd\":\"choose\",\"index\":1}")
	assert_eq(run.run_phase, RunSession.PHASE_FIGHT)
	assert_eq(str((run.snapshot()["enemy"] as Dictionary)["id"]), "enemy_shigandang")


func _defeat_current_enemy(run: RunSession) -> void:
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
