extends GutTest


func test_the_stage_is_an_optional_stop_on_the_paper_lane() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	assert_true(run.travel(_open_index(run, "纸扎巷")))
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	assert_true(run.travel(_open_index(run, "井台")))
	assert_true(run.pick_choice(2))
	assert_eq(_open_index(run, "纸马桥") >= 0, true)
	assert_eq(_open_index(run, "戏台") >= 0, true)
	assert_true(run.travel(_open_index(run, "戏台")))
	assert_eq(str((run.snapshot()["event"] as Dictionary)["title"]), "戏台")
	assert_true(run.pick_choice(2))
	assert_eq(run.run_phase, RunSession.PHASE_FIGHT)
	var enemy: Dictionary = run.snapshot()["enemy"]
	assert_eq(str(enemy["id"]), "enemy_wusheng")
	assert_eq(str(enemy["name"]), "武生")
	assert_eq(str(enemy["intent"]), "attack")
	assert_eq(int(enemy["intentValue"]), 11)
	assert_eq(int(enemy["maxHp"]), 32)
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	assert_eq(_open_index(run, "纸马桥") >= 0, true)
	assert_eq(_open_index(run, "戏台"), -1)


func test_drying_nets_is_an_optional_stop_on_the_river() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	assert_true(run.travel(_open_index(run, "河埠")))
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	assert_true(run.travel(_open_index(run, "芦席")))
	assert_true(run.pick_choice(2))
	assert_eq(_open_index(run, "渡口") >= 0, true)
	assert_eq(_open_index(run, "晒网") >= 0, true)
	assert_true(run.travel(_open_index(run, "晒网")))
	assert_eq(str((run.snapshot()["event"] as Dictionary)["title"]), "晒网")
	var before: int = run.deck_ids.size()
	var incense: int = run.incense
	assert_true(run.pick_choice(1))
	assert_eq(run.deck_ids[run.deck_ids.size() - 1], "card_cast_net")
	assert_eq(run.deck_ids.size(), before + 1)
	assert_eq(run.incense, incense - 7)
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(run, "渡口") >= 0, true)
	var fight: RunSession = RunSession.new()
	fight.start_fight(1)
	assert_true(fight.travel(_open_index(fight, "河埠")))
	fight.state.enemies[0].hp = 0
	assert_true(fight.end_player_turn())
	assert_true(fight.choose_reward(0))
	assert_true(fight.travel(_open_index(fight, "芦席")))
	assert_true(fight.pick_choice(2))
	assert_true(fight.travel(_open_index(fight, "晒网")))
	assert_true(fight.pick_choice(2))
	var enemy: Dictionary = fight.snapshot()["enemy"]
	assert_eq(str(enemy["id"]), "enemy_fisher")
	assert_eq(str(enemy["name"]), "渔人")
	assert_eq(str(enemy["intent"]), "defend")
	assert_eq(int(enemy["intentValue"]), 5)
	assert_eq(int(enemy["maxHp"]), 35)


func test_side_stop_cards_resolve_from_effects() -> void:
	var gong: CardData = JsonLoader.load_card("res://data/cards/card_gong.json")
	assert_eq(gong.card_name, "敲锣")
	assert_eq(CardText.describe_card(gong), "伤害 7")
	var net: CardData = JsonLoader.load_card("res://data/cards/card_cast_net.json")
	assert_true(CardText.describe_card(net).find("脆弱 2") >= 0)
	var paint: CardData = JsonLoader.load_card("res://data/cards/card_face_paint.json")
	assert_eq(paint.card_name, "开脸")
	assert_true(CardText.describe_card(paint).find("灼烧 1") >= 0)
	assert_true(CardText.describe_card(paint).find("护体 2") >= 0)
	var mend: CardData = JsonLoader.load_card("res://data/cards/card_mend_net.json")
	assert_eq(CardText.describe_card(mend).find("抽 2 张") >= 0, true)
	var shout: CardData = JsonLoader.load_card("res://data/cards/card_opera_shout.json")
	assert_true(CardText.describe_card(shout).find("虚弱 1") >= 0)
	assert_true(CardText.describe_card(shout).find("易伤 1") >= 0)


func _open_index(run: RunSession, node_name: String) -> int:
	var nodes: Array = (run.snapshot()["map"] as Dictionary)["nodes"]
	for i in nodes.size():
		var node: Dictionary = nodes[i]
		if str(node["name"]) == node_name and str(node["state"]) == "open":
			return int(node["key"]) - 1
	return -1
