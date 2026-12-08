extends GutTest


func test_run_opens_on_a_branching_map() -> void:
	var run: RunSession = RunSession.new()
	assert_true(run.start_fight(1))
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(run.incense, 20)
	assert_eq(run.deck_ids.size(), StarterEncounter.deck_plan().size())
	var snap: Dictionary = run.snapshot()
	assert_eq(str(snap["roadName"]), "纸巷")
	assert_eq(str(snap["result"]), "")
	assert_eq(_open_index(run, "纸扎巷") >= 0, true)
	assert_eq(_open_index(run, "香烛铺") >= 0, true)
	assert_eq(_open_index(run, "石坊"), -1)
	assert_false(run.play_hand_index(0))
	assert_false(run.travel(9))
	assert_eq(run.run_phase, RunSession.PHASE_MAP)


func test_winning_returns_to_the_map_with_incense_and_a_card() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	assert_true(run.travel(_open_index(run, "纸扎巷")))
	assert_eq(run.run_phase, RunSession.PHASE_FIGHT)
	assert_eq(str((run.snapshot()["enemy"] as Dictionary)["name"]), "纸扎童子")
	_defeat_current_enemy(run)
	var snap: Dictionary = run.snapshot()
	assert_eq(str(snap["runPhase"]), RunSession.PHASE_REWARD)
	assert_eq(str(snap["result"]), "")
	assert_eq(run.incense, 32)
	var offers: Array = snap["offers"]
	assert_eq(offers.size(), RunSession.OFFER_COUNT)
	var offer_id: String = str(offers[0]["id"])
	var before: int = run.deck_ids.size()
	assert_true(run.choose_reward(0))
	assert_eq(run.deck_ids.size(), before + 1)
	assert_eq(run.deck_ids[run.deck_ids.size() - 1], offer_id)
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(run, "井台") >= 0, true)
	assert_eq(_open_index(run, "纸马桥"), -1)
	assert_eq(str((run.snapshot()["enemy"] as Dictionary)["id"]), "enemy_paper_doll")
	assert_false(run.choose_reward(0))


func test_next_fight_is_the_chosen_node() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	_win(run, "纸扎巷")
	assert_true(run.choose_reward(0))
	assert_true(run.travel(_open_index(run, "井台")))
	assert_eq(run.run_phase, RunSession.PHASE_EVENT)
	assert_true(run.pick_choice(2))
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_true(run.travel(_open_index(run, "纸马桥")))
	var enemy: Dictionary = run.snapshot()["enemy"]
	assert_eq(str(enemy["id"]), "enemy_paper_horse")
	assert_eq(str(enemy["name"]), "纸马")
	assert_eq(str(enemy["intent"]), "attack")
	assert_eq(int(enemy["intentValue"]), 8)
	assert_eq(int(enemy["maxHp"]), 36)


func test_shop_buy_remove_and_leave() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	assert_true(run.travel(_open_index(run, "香烛铺")))
	assert_eq(run.run_phase, RunSession.PHASE_SHOP)
	var shop: Dictionary = run.snapshot()["shop"]
	var wares: Array = shop["wares"]
	assert_eq(wares.size(), RunSession.SHOP_COUNT)
	var price: int = int(wares[0]["price"])
	var ware_id: String = str(wares[0]["id"])
	var before: int = run.deck_ids.size()
	assert_true(run.buy_ware(0))
	assert_eq(run.incense, 20 - price)
	assert_eq(run.deck_ids[run.deck_ids.size() - 1], ware_id)
	assert_false(run.buy_ware(0))
	run.incense = 0
	assert_false(run.buy_ware(1))
	run.incense = RunSession.REMOVE_COST
	assert_true(run.remove_deck_card(0))
	assert_eq(run.deck_ids.size(), before)
	assert_eq(run.incense, 0)
	assert_false(run.remove_deck_card(0))
	assert_true(run.leave_shop())
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(run, "土地龛") >= 0, true)
	assert_eq(_open_index(run, "纸马桥"), -1)
	assert_eq(_open_index(run, "石坊"), -1)
	assert_false(run.buy_ware(0))
	assert_false(run.leave_shop())


func test_defeat_ends_the_run() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	assert_true(run.travel(0))
	run.state.player.hp = 0
	assert_true(run.end_player_turn())
	var snap: Dictionary = run.snapshot()
	assert_eq(str(snap["runPhase"]), RunSession.PHASE_DONE)
	assert_eq(str(snap["result"]), "defeat")
	assert_false(run.choose_reward(0))
	assert_false(run.travel(0))


func test_last_node_is_a_victory_and_restart_resets() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	_win(run, "纸扎巷")
	assert_true(run.choose_reward(1))
	assert_true(run.travel(_open_index(run, "井台")))
	assert_true(run.pick_choice(2))
	_win(run, "纸马桥")
	assert_true(run.choose_reward(1))
	assert_true(run.travel(_open_index(run, "纸铺")))
	assert_true(run.pick_choice(2))
	_win(run, "石坊")
	assert_true(run.choose_reward(1))
	assert_eq(run.incense, 70)
	assert_eq(_open_index(run, "门槛") >= 0, true)
	assert_eq(_open_index(run, "出巷"), -1)
	assert_true(run.travel(_open_index(run, "门槛")))
	assert_true(run.pick_choice(2))
	assert_true(run.travel(_open_index(run, "出巷")))
	assert_eq(run.run_phase, RunSession.PHASE_EVENT)
	assert_eq(str((run.snapshot()["event"] as Dictionary)["title"]), "出巷")
	assert_true(run.pick_choice(0))
	var snap: Dictionary = run.snapshot()
	assert_eq(str(snap["runPhase"]), RunSession.PHASE_DONE)
	assert_eq(str(snap["result"]), "victory")
	run.restart_fight()
	snap = run.snapshot()
	assert_eq(str(snap["runPhase"]), RunSession.PHASE_MAP)
	assert_eq(int(snap["incense"]), 20)
	assert_eq(int(snap["deckSize"]), StarterEncounter.deck_plan().size())
	assert_eq(_open_index(run, "纸扎巷") >= 0, true)


func test_bad_commands_do_not_move_the_run() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	run.apply_command("{\"cmd\":\"dance\"}")
	run.apply_command("{\"cmd\":\"buy\",\"index\":0}")
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(run.incense, 20)
	run.apply_command("{\"cmd\":\"travel\",\"index\":1}")
	assert_eq(run.run_phase, RunSession.PHASE_SHOP)


func test_unknown_node_kind_is_rejected() -> void:
	var road: RoadAct = RoadAct.new()
	var data: Dictionary = {
		"id": "bad",
		"name": "坏路",
		"incense_start": 0,
		"nodes": [
			{"id": "only", "name": "歇脚", "kind": "rest", "column": 0, "row": 0, "next": []},
		],
	}
	assert_false(road.load_from_dict(data, "test road"))


func _win(run: RunSession, node_name: String) -> void:
	assert_true(run.travel(_open_index(run, node_name)))
	_defeat_current_enemy(run)


func _defeat_current_enemy(run: RunSession) -> void:
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())


func _open_index(run: RunSession, node_name: String) -> int:
	var nodes: Array = (run.snapshot()["map"] as Dictionary)["nodes"]
	for i in nodes.size():
		var node: Dictionary = nodes[i]
		if str(node["name"]) == node_name and str(node["state"]) == "open":
			return int(node["key"]) - 1
	return -1
