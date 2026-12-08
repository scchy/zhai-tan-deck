extends GutTest


func test_the_lane_exit_is_a_scene_on_both_roads() -> void:
	var paper: RunSession = _at_the_exit("纸扎巷")
	assert_eq(paper.run_phase, RunSession.PHASE_EVENT)
	assert_eq(str((paper.snapshot()["event"] as Dictionary)["title"]), "出巷")
	assert_eq(paper.run_result, "")
	var river: RunSession = _at_the_exit("河埠")
	assert_eq(str((river.snapshot()["event"] as Dictionary)["title"]), "出巷")
	assert_eq(river.run_phase, RunSession.PHASE_EVENT)


func test_every_exit_choice_leaves_the_lane() -> void:
	var rest: RunSession = _at_the_exit("纸扎巷")
	var hurt: int = rest.player_hp
	rest.player_hp = hurt - 10
	assert_true(rest.pick_choice(0))
	assert_eq(rest.run_phase, RunSession.PHASE_DONE)
	assert_eq(rest.run_result, "victory")
	assert_eq(rest.player_hp, hurt - 2)
	assert_false(rest.travel(0))

	var permit: RunSession = _at_the_exit("纸扎巷")
	var before: int = permit.deck_ids.size()
	assert_true(permit.pick_choice(1))
	assert_eq(permit.run_phase, RunSession.PHASE_DONE)
	assert_eq(permit.run_result, "victory")
	assert_eq(permit.deck_ids[permit.deck_ids.size() - 1], "card_road_pass")
	assert_eq(permit.deck_ids.size(), before + 1)

	var incense: RunSession = _at_the_exit("纸扎巷")
	incense.player_hp = 20
	var held: int = incense.incense
	assert_true(incense.pick_choice(2))
	assert_eq(incense.run_phase, RunSession.PHASE_DONE)
	assert_eq(incense.incense, held - 6)
	assert_eq(incense.player_hp, 32)
	var broke: RunSession = _at_the_exit("纸扎巷")
	broke.incense = 5
	assert_false(broke.pick_choice(2))
	assert_eq(broke.run_phase, RunSession.PHASE_EVENT)


func test_exit_cards_resolve_from_effects() -> void:
	var road: CardData = JsonLoader.load_card("res://data/cards/card_road_pass.json")
	assert_eq(road.card_name, "路引")
	assert_true(CardText.describe_card(road).find("抽 1 张") >= 0)
	assert_true(CardText.describe_card(road).find("护体 4") >= 0)
	var nail: CardData = JsonLoader.load_card("res://data/cards/card_door_nail.json")
	assert_true(CardText.describe_card(nail).find("伤害 4") >= 0)
	assert_true(CardText.describe_card(nail).find("易伤 1") >= 0)
	var send: CardData = JsonLoader.load_card("res://data/cards/card_send_off.json")
	assert_eq(send.card_name, "送神")
	assert_true(CardText.describe_card(send).find("煞气 +2") >= 0)
	assert_true(CardText.describe_card(send).find("护体 2") >= 0)
	var lamp: CardData = JsonLoader.load_card("res://data/cards/card_return_lamp.json")
	assert_true(CardText.describe_card(lamp).find("虚弱 2") >= 0)
	var seal: CardData = JsonLoader.load_card("res://data/cards/card_seal_strip.json")
	assert_eq(seal.yang_cost, 2)
	assert_true(CardText.describe_card(seal).find("护体 5") >= 0)
	assert_true(CardText.describe_card(seal).find("脆弱 2") >= 0)


func _at_the_exit(first_stop: String) -> RunSession:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	if first_stop == "河埠":
		_win(run, "河埠")
		assert_true(run.choose_reward(0))
		assert_true(run.travel(_open_index(run, "芦席")))
		assert_true(run.pick_choice(2))
		_win(run, "渡口")
		assert_true(run.choose_reward(0))
		assert_true(run.travel(_open_index(run, "茶棚")))
		assert_true(run.pick_choice(2))
		assert_true(run.travel(_open_index(run, "门槛")))
		assert_true(run.pick_choice(2))
	else:
		_win(run, "纸扎巷")
		assert_true(run.choose_reward(0))
		assert_true(run.travel(_open_index(run, "井台")))
		assert_true(run.pick_choice(2))
		_win(run, "纸马桥")
		assert_true(run.choose_reward(0))
		assert_true(run.travel(_open_index(run, "纸铺")))
		assert_true(run.pick_choice(2))
		_win(run, "石坊")
		assert_true(run.choose_reward(0))
		assert_true(run.travel(_open_index(run, "门槛")))
		assert_true(run.pick_choice(2))
	assert_true(run.travel(_open_index(run, "出巷")))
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
