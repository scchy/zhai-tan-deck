extends GutTest


func test_the_lantern_is_optional_after_the_sill() -> void:
	var paper: RunSession = _at_the_sill("纸扎巷")
	assert_eq(_open_index(paper, "出巷") >= 0, true)
	assert_eq(_open_index(paper, "灯下") >= 0, true)
	var incense: int = paper.incense
	var before: int = paper.deck_ids.size()
	assert_true(paper.travel(_open_index(paper, "灯下")))
	assert_eq(str((paper.snapshot()["event"] as Dictionary)["title"]), "灯下")
	assert_true(paper.pick_choice(1))
	assert_eq(paper.deck_ids[paper.deck_ids.size() - 1], "card_paper_lantern")
	assert_eq(paper.deck_ids.size(), before + 1)
	assert_eq(paper.incense, incense - 8)
	assert_eq(paper.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(paper, "出巷") >= 0, true)
	assert_eq(_open_index(paper, "灯下"), -1)

	var river: RunSession = _at_the_sill("河埠")
	var hp: int = river.player_hp
	assert_true(river.travel(_open_index(river, "出巷")))
	assert_eq(river.run_phase, RunSession.PHASE_EVENT)
	assert_eq(str((river.snapshot()["event"] as Dictionary)["title"]), "出巷")
	assert_eq(river.player_hp, hp)


func test_lantern_cards_resolve_from_effects() -> void:
	var lamp: CardData = JsonLoader.load_card("res://data/cards/card_paper_lantern.json")
	assert_eq(lamp.card_name, "纸灯")
	assert_true(CardText.describe_card(lamp).find("伤害 4") >= 0)
	assert_true(CardText.describe_card(lamp).find("灼烧 1") >= 0)
	var spark: CardData = JsonLoader.load_card("res://data/cards/card_lamp_spark.json")
	assert_eq(spark.card_name, "灯花")
	assert_true(CardText.describe_card(spark).find("煞气 +1") >= 0)
	assert_true(CardText.describe_card(spark).find("伤害 4") >= 0)
	var stub: CardData = JsonLoader.load_card("res://data/cards/card_stub_candle.json")
	assert_eq(stub.card_name, "残烛")
	assert_true(CardText.describe_card(stub).find("护体 4") >= 0)
	assert_true(CardText.describe_card(stub).find("灼烧 1") >= 0)
	var guide: CardData = JsonLoader.load_card("res://data/cards/card_guide_light.json")
	assert_eq(guide.card_name, "引路")
	assert_eq(guide.yang_cost, 2)
	assert_true(CardText.describe_card(guide).find("抽 2 张") >= 0)
	assert_true(CardText.describe_card(guide).find("护体 3") >= 0)


func _at_the_sill(first_stop: String) -> RunSession:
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
