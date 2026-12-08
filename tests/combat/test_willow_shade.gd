extends GutTest


func test_the_willows_are_optional_after_the_reeds() -> void:
	var run: RunSession = _after_the_reeds()
	assert_eq(_open_index(run, "渡口") >= 0, true)
	assert_eq(_open_index(run, "晒网") >= 0, true)
	assert_eq(_open_index(run, "鱼市") >= 0, true)
	assert_eq(_open_index(run, "柳荫") >= 0, true)
	assert_true(run.travel(_open_index(run, "柳荫")))
	assert_eq(str((run.snapshot()["event"] as Dictionary)["title"]), "柳荫")
	var before: int = run.deck_ids.size()
	var incense: int = run.incense
	assert_true(run.pick_choice(1))
	assert_eq(run.deck_ids[run.deck_ids.size() - 1], "card_rain_hat")
	assert_eq(run.deck_ids.size(), before + 1)
	assert_eq(run.incense, incense - 9)
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(run, "渡口") >= 0, true)
	assert_eq(_open_index(run, "柳荫"), -1)
	var scratch: RunSession = _after_the_reeds()
	var hp: int = scratch.player_hp
	assert_true(scratch.travel(_open_index(scratch, "柳荫")))
	assert_true(scratch.pick_choice(2))
	assert_eq(scratch.player_hp, hp - 2)
	assert_eq(scratch.deck_ids[scratch.deck_ids.size() - 1], "card_willow_wand")
	assert_eq(scratch.run_phase, RunSession.PHASE_MAP)


func test_willow_cards_resolve_from_effects() -> void:
	var hat: CardData = JsonLoader.load_card("res://data/cards/card_rain_hat.json")
	assert_eq(hat.card_name, "斗笠")
	assert_true(CardText.describe_card(hat).find("护体 5") >= 0)
	assert_true(CardText.describe_card(hat).find("虚弱 1") >= 0)
	var wand: CardData = JsonLoader.load_card("res://data/cards/card_willow_wand.json")
	assert_eq(wand.card_name, "柳枝")
	assert_true(CardText.describe_card(wand).find("伤害 3") >= 0)
	assert_true(CardText.describe_card(wand).find("脆弱 1") >= 0)
	var fluff: CardData = JsonLoader.load_card("res://data/cards/card_catkin.json")
	assert_eq(fluff.card_name, "柳絮")
	assert_true(CardText.describe_card(fluff).find("煞气 -2") >= 0)
	assert_true(CardText.describe_card(fluff).find("护体 3") >= 0)
	var weave: CardData = JsonLoader.load_card("res://data/cards/card_mat_weave.json")
	assert_eq(weave.card_name, "席纹")
	assert_true(CardText.describe_card(weave).find("护体 3") >= 0)
	assert_true(CardText.describe_card(weave).find("脆弱 1") >= 0)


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
