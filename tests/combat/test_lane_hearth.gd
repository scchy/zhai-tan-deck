extends GutTest


func test_the_hearth_is_optional_after_the_sill() -> void:
	var paper: RunSession = _at_the_sill("纸扎巷")
	assert_eq(_open_index(paper, "出巷") >= 0, true)
	assert_eq(_open_index(paper, "灯下") >= 0, true)
	assert_eq(_open_index(paper, "炉边") >= 0, true)
	var incense: int = paper.incense
	var before: int = paper.deck_ids.size()
	assert_true(paper.travel(_open_index(paper, "炉边")))
	assert_eq(str((paper.snapshot()["event"] as Dictionary)["title"]), "炉边")
	assert_true(paper.pick_choice(1))
	assert_eq(paper.deck_ids[paper.deck_ids.size() - 1], "card_rice_cake")
	assert_eq(paper.deck_ids.size(), before + 1)
	assert_eq(paper.incense, incense - 7)
	assert_eq(paper.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(paper, "出巷") >= 0, true)
	assert_eq(_open_index(paper, "炉边"), -1)

	var river: RunSession = _at_the_sill("河埠")
	var hp: int = river.player_hp
	assert_true(river.travel(_open_index(river, "炉边")))
	assert_true(river.pick_choice(2))
	assert_eq(river.player_hp, mini(hp + 4, StarterEncounter.PLAYER_HP))
	assert_eq(river.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(river, "出巷") >= 0, true)


func test_hearth_cards_resolve_from_effects() -> void:
	var cake: CardData = JsonLoader.load_card("res://data/cards/card_rice_cake.json")
	assert_eq(cake.card_name, "炊饼")
	assert_true(CardText.describe_card(cake).find("护体 5") >= 0)
	assert_true(CardText.describe_card(cake).find("脆弱 1") >= 0)
	var wood: CardData = JsonLoader.load_card("res://data/cards/card_kindling.json")
	assert_eq(wood.card_name, "柴火")
	assert_true(CardText.describe_card(wood).find("伤害 3") >= 0)
	assert_true(CardText.describe_card(wood).find("灼烧 2") >= 0)
	var ash: CardData = JsonLoader.load_card("res://data/cards/card_hearth_ash.json")
	assert_eq(ash.card_name, "炉灰")
	assert_true(CardText.describe_card(ash).find("煞气 -1") >= 0)
	assert_true(CardText.describe_card(ash).find("虚弱 2") >= 0)
	var broth: CardData = JsonLoader.load_card("res://data/cards/card_hot_broth.json")
	assert_eq(broth.card_name, "热汤")
	assert_true(CardText.describe_card(broth).find("伤害 2") >= 0)
	assert_true(CardText.describe_card(broth).find("护体 5") >= 0)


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
