extends GutTest


func test_event_opens_with_choices_and_rejects_a_bad_index() -> void:
	var run: RunSession = _run_at_well()
	assert_eq(run.run_phase, RunSession.PHASE_EVENT)
	var scene: Dictionary = run.snapshot()["event"]
	assert_eq(str(scene["title"]), "井台")
	var choices: Array = scene["choices"]
	assert_eq(choices.size(), 3)
	assert_false(str(choices[0]["label"]).is_empty())
	assert_false(str(choices[0]["text"]).is_empty())
	assert_false(run.pick_choice(9))
	assert_eq(run.run_phase, RunSession.PHASE_EVENT)
	run.pick_choice(2)
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_false(run.pick_choice(0))


func test_well_can_heal_damage_or_leave() -> void:
	var healed: RunSession = _run_at_well()
	healed.player_hp = 30
	var before: int = healed.incense
	assert_true(healed.pick_choice(0))
	assert_eq(healed.player_hp, 40)
	assert_eq(healed.incense, before - 6)
	assert_eq(healed.run_phase, RunSession.PHASE_MAP)
	var hurt: RunSession = _run_at_well()
	before = hurt.incense
	assert_true(hurt.pick_choice(1))
	assert_eq(hurt.player_hp, StarterEncounter.PLAYER_HP - 5)
	assert_eq(hurt.incense, before + 10)
	assert_eq(hurt.run_phase, RunSession.PHASE_MAP)
	var broke: RunSession = _run_at_well()
	broke.incense = 0
	assert_false(broke.pick_choice(0))
	assert_eq(broke.run_phase, RunSession.PHASE_EVENT)
	var fatal: RunSession = _run_at_well()
	fatal.player_hp = 3
	assert_true(fatal.pick_choice(1))
	assert_eq(fatal.player_hp, 0)
	assert_eq(fatal.run_phase, RunSession.PHASE_DONE)
	assert_eq(str(fatal.snapshot()["result"]), "defeat")


func test_niche_status_reaches_the_next_fight_and_a_choice_can_start_one() -> void:
	var blessed: RunSession = _run_at_niche()
	var before: int = blessed.incense
	assert_true(blessed.pick_choice(1))
	assert_eq(blessed.incense, before + 8)
	assert_eq(blessed.run_phase, RunSession.PHASE_MAP)
	assert_true(blessed.travel(_open_index(blessed, "纸马桥")))
	assert_eq(blessed.state.player.get_status(Combatant.STATUS_WEAK), 1)
	assert_eq(blessed.state.player.hp, StarterEncounter.PLAYER_HP)
	var fight: RunSession = _run_at_niche()
	assert_true(fight.pick_choice(2))
	assert_eq(fight.run_phase, RunSession.PHASE_FIGHT)
	assert_eq(str((fight.snapshot()["enemy"] as Dictionary)["id"]), "enemy_paper_doll")
	assert_false(fight.pick_choice(0))


func test_stall_adds_removes_and_transforms_a_card() -> void:
	var added: RunSession = _run_at_stall()
	var before_deck: int = added.deck_ids.size()
	var before_incense: int = added.incense
	assert_true(added.pick_choice(0))
	assert_eq(added.deck_ids.size(), before_deck + 1)
	assert_eq(added.deck_ids[added.deck_ids.size() - 1], "card_yellow_paper_armor")
	assert_eq(added.incense, before_incense - 8)
	assert_eq(added.run_phase, RunSession.PHASE_MAP)
	var removed: RunSession = _run_at_stall()
	before_deck = removed.deck_ids.size()
	assert_true(removed.pick_choice(1))
	assert_eq(removed.deck_ids.size(), before_deck - 1)
	assert_eq(removed.run_phase, RunSession.PHASE_MAP)
	var swapped: RunSession = _run_at_stall()
	before_deck = swapped.deck_ids.size()
	assert_true(swapped.pick_choice(2))
	assert_eq(swapped.deck_ids.size(), before_deck)
	assert_eq(swapped.deck_ids[0], "card_draw_lots")
	assert_eq(swapped.run_phase, RunSession.PHASE_MAP)
	var broke: RunSession = _run_at_stall()
	broke.incense = 0
	before_deck = broke.deck_ids.size()
	assert_false(broke.pick_choice(0))
	assert_eq(broke.deck_ids.size(), before_deck)
	assert_eq(broke.run_phase, RunSession.PHASE_EVENT)


func test_restart_leaves_the_event() -> void:
	var run: RunSession = _run_at_well()
	run.player_hp = 20
	run.restart_fight()
	var snap: Dictionary = run.snapshot()
	assert_eq(str(snap["runPhase"]), RunSession.PHASE_MAP)
	assert_eq(int(snap["incense"]), 20)
	assert_eq(int(snap["playerHp"]), StarterEncounter.PLAYER_HP)
	assert_eq(_open_index(run, "纸扎巷") >= 0, true)


func _run_at_well() -> RunSession:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	_win(run, "纸扎巷")
	assert_true(run.choose_reward(0))
	assert_true(run.travel(_open_index(run, "井台")))
	return run


func _run_at_niche() -> RunSession:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	assert_true(run.travel(_open_index(run, "香烛铺")))
	assert_true(run.leave_shop())
	assert_true(run.travel(_open_index(run, "土地龛")))
	return run


func _run_at_stall() -> RunSession:
	var run: RunSession = _run_at_well()
	assert_true(run.pick_choice(2))
	_win(run, "纸马桥")
	assert_true(run.choose_reward(0))
	assert_true(run.travel(_open_index(run, "纸铺")))
	return run


func _win(run: RunSession, node_name: String) -> void:
	assert_true(run.travel(_open_index(run, node_name)))
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())


func _open_index(run: RunSession, node_name: String) -> int:
	var nodes: Array = (run.snapshot()["map"] as Dictionary)["nodes"]
	for i in nodes.size():
		var node: Dictionary = nodes[i]
		if str(node["name"]) == node_name and str(node["state"]) == "open":
			return int(node["key"]) - 1
	return -1
