extends GutTest


func test_drums_are_optional_after_the_horse() -> void:
	var run: RunSession = _after_the_horse()
	assert_eq(_open_index(run, "纸铺") >= 0, true)
	assert_eq(_open_index(run, "锣鼓") >= 0, true)
	assert_true(run.travel(_open_index(run, "锣鼓")))
	assert_eq(str((run.snapshot()["event"] as Dictionary)["title"]), "锣鼓")
	assert_true(run.pick_choice(2))
	assert_eq(run.run_phase, RunSession.PHASE_FIGHT)
	var enemy: Dictionary = run.snapshot()["enemy"]
	assert_eq(str(enemy["id"]), "enemy_gonger")
	assert_eq(str(enemy["name"]), "锣手")
	assert_eq(str(enemy["intent"]), "defend")
	assert_eq(int(enemy["intentValue"]), 10)
	assert_eq(int(enemy["maxHp"]), 28)
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	assert_eq(_open_index(run, "纸铺") >= 0, true)
	assert_eq(_open_index(run, "锣鼓"), -1)


func test_the_fish_market_is_optional_after_the_reeds() -> void:
	var run: RunSession = _after_the_reeds()
	assert_eq(_open_index(run, "渡口") >= 0, true)
	assert_eq(_open_index(run, "晒网") >= 0, true)
	assert_eq(_open_index(run, "鱼市") >= 0, true)
	assert_true(run.travel(_open_index(run, "鱼市")))
	assert_eq(str((run.snapshot()["event"] as Dictionary)["title"]), "鱼市")
	var before: int = run.deck_ids.size()
	var incense: int = run.incense
	assert_true(run.pick_choice(1))
	assert_eq(run.deck_ids[run.deck_ids.size() - 1], "card_dried_fish")
	assert_eq(run.deck_ids.size(), before + 1)
	assert_eq(run.incense, incense - 6)
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(run, "渡口") >= 0, true)
	var fight: RunSession = _after_the_reeds()
	assert_true(fight.travel(_open_index(fight, "鱼市")))
	assert_true(fight.pick_choice(2))
	var enemy: Dictionary = fight.snapshot()["enemy"]
	assert_eq(str(enemy["id"]), "enemy_fishmonger")
	assert_eq(str(enemy["name"]), "鱼贩")
	assert_eq(str(enemy["intent"]), "attack")
	assert_eq(int(enemy["intentValue"]), 12)
	assert_eq(int(enemy["maxHp"]), 36)


func test_mid_stop_cards_resolve_from_effects() -> void:
	var loud: CardData = JsonLoader.load_card("res://data/cards/card_loud_gong.json")
	assert_eq(loud.card_name, "响锣")
	assert_true(CardText.describe_card(loud).find("伤害 4") >= 0)
	assert_true(CardText.describe_card(loud).find("灼烧 2") >= 0)
	var dried: CardData = JsonLoader.load_card("res://data/cards/card_dried_fish.json")
	assert_true(CardText.describe_card(dried).find("护体 6") >= 0)
	assert_true(CardText.describe_card(dried).find("煞气 -1") >= 0)
	var bronze: CardData = JsonLoader.load_card("res://data/cards/card_bronze_gong.json")
	assert_eq(CardText.describe_card(bronze).find("抽 1 张") >= 0, true)
	var salt: CardData = JsonLoader.load_card("res://data/cards/card_salt_fish.json")
	assert_eq(CardText.describe_card(salt), "脆弱 2")
	var pause: CardData = JsonLoader.load_card("res://data/cards/card_interlude.json")
	assert_eq(pause.card_name, "过场")
	assert_true(CardText.describe_card(pause).find("抽 2 张") >= 0)
	assert_true(CardText.describe_card(pause).find("护体 2") >= 0)


func _after_the_horse() -> RunSession:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	assert_true(run.travel(_open_index(run, "纸扎巷")))
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	assert_true(run.travel(_open_index(run, "井台")))
	assert_true(run.pick_choice(2))
	assert_true(run.travel(_open_index(run, "纸马桥")))
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	return run


func _after_the_reeds() -> RunSession:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	assert_true(run.travel(_open_index(run, "河埠")))
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	assert_true(run.travel(_open_index(run, "芦席")))
	assert_true(run.pick_choice(2))
	return run


func _open_index(run: RunSession, node_name: String) -> int:
	var nodes: Array = (run.snapshot()["map"] as Dictionary)["nodes"]
	for i in nodes.size():
		var node: Dictionary = nodes[i]
		if str(node["name"]) == node_name and str(node["state"]) == "open":
			return int(node["key"]) - 1
	return -1
