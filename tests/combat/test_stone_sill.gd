extends GutTest


func test_the_sill_is_on_the_way_out_of_both_roads() -> void:
	var paper: RunSession = _before_the_exit("纸扎巷")
	assert_eq(_open_index(paper, "门槛") >= 0, true)
	assert_eq(_open_index(paper, "出巷"), -1)
	assert_true(paper.travel(_open_index(paper, "门槛")))
	assert_eq(str((paper.snapshot()["event"] as Dictionary)["title"]), "门槛")
	var incense: int = paper.incense
	var before: int = paper.deck_ids.size()
	assert_true(paper.pick_choice(1))
	assert_eq(paper.deck_ids[paper.deck_ids.size() - 1], "card_cloth_shoe")
	assert_eq(paper.deck_ids.size(), before + 1)
	assert_eq(paper.incense, incense - 8)
	assert_eq(paper.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(paper, "出巷") >= 0, true)
	assert_eq(_open_index(paper, "门槛"), -1)

	var river: RunSession = _before_the_exit("河埠")
	assert_eq(_open_index(river, "门槛") >= 0, true)
	assert_eq(_open_index(river, "出巷"), -1)
	var hp: int = river.player_hp
	assert_true(river.travel(_open_index(river, "门槛")))
	assert_true(river.pick_choice(0))
	assert_eq(river.player_hp, mini(hp + 6, StarterEncounter.PLAYER_HP))
	assert_eq(river.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(river, "出巷") >= 0, true)


func test_sill_cards_resolve_from_effects() -> void:
	var shoe: CardData = JsonLoader.load_card("res://data/cards/card_cloth_shoe.json")
	assert_eq(shoe.card_name, "布鞋")
	assert_true(CardText.describe_card(shoe).find("护体 6") >= 0)
	assert_true(CardText.describe_card(shoe).find("煞气 +1") >= 0)
	var step: CardData = JsonLoader.load_card("res://data/cards/card_stone_step.json")
	assert_eq(step.card_name, "石阶")
	assert_true(CardText.describe_card(step).find("伤害 3") >= 0)
	assert_true(CardText.describe_card(step).find("易伤 2") >= 0)
	var guest: CardData = JsonLoader.load_card("res://data/cards/card_see_guest.json")
	assert_eq(guest.card_name, "送客")
	assert_true(CardText.describe_card(guest).find("抽 1 张") >= 0)
	assert_true(CardText.describe_card(guest).find("虚弱 2") >= 0)
	var thread: CardData = JsonLoader.load_card("res://data/cards/card_shoe_thread.json")
	assert_eq(thread.card_name, "鞋线")
	assert_eq(thread.yang_cost, 2)
	assert_true(CardText.describe_card(thread).find("护体 7") >= 0)
	assert_true(CardText.describe_card(thread).find("抽 1 张") >= 0)


func _before_the_exit(first_stop: String) -> RunSession:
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
