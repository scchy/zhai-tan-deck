extends GutTest


func test_the_wharf_is_a_second_way_out() -> void:
	var run: RunSession = RunSession.new()
	assert_true(run.start_fight(1))
	assert_eq(_open_index(run, "河埠") >= 0, true)
	assert_eq(_open_index(run, "纸扎巷") >= 0, true)
	assert_true(run.travel(_open_index(run, "河埠")))
	assert_eq(run.run_phase, RunSession.PHASE_FIGHT)
	var enemy: Dictionary = run.snapshot()["enemy"]
	assert_eq(str(enemy["id"]), "enemy_river_lamp")
	assert_eq(str(enemy["name"]), "河灯")
	assert_eq(str(enemy["intent"]), "defend")
	assert_eq(int(enemy["intentValue"]), 7)
	assert_eq(int(enemy["maxHp"]), 40)
	assert_ne(int(enemy["maxHp"]), 30)
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_eq(run.incense, 38)
	assert_eq(run.run_phase, RunSession.PHASE_REWARD)
	assert_true(run.choose_reward(0))
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(run, "芦席") >= 0, true)
	assert_eq(_open_index(run, "纸马桥"), -1)
	assert_eq(_open_index(run, "出巷"), -1)
	assert_true(run.travel(_open_index(run, "芦席")))
	assert_eq(run.run_phase, RunSession.PHASE_EVENT)
	assert_eq(str((run.snapshot()["event"] as Dictionary)["title"]), "芦席")
	var before: int = run.incense
	assert_true(run.pick_choice(2))
	assert_eq(run.player_hp, StarterEncounter.PLAYER_HP - 4)
	assert_eq(run.incense, before + 12)
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(run, "渡口") >= 0, true)
	assert_eq(_open_index(run, "出巷"), -1)
	assert_true(run.travel(_open_index(run, "渡口")))
	var ferryman: Dictionary = run.snapshot()["enemy"]
	assert_eq(str(ferryman["id"]), "enemy_ferryman")
	assert_eq(str(ferryman["name"]), "摆渡人")
	assert_eq(str(ferryman["intent"]), "attack")
	assert_eq(int(ferryman["intentValue"]), 10)
	assert_eq(int(ferryman["maxHp"]), 38)
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_eq(run.incense, before + 12 + 14)
	assert_true(run.choose_reward(0))
	assert_true(run.travel(_open_index(run, "茶棚")))
	assert_eq(str((run.snapshot()["event"] as Dictionary)["title"]), "茶棚")
	var tea_incense: int = run.incense
	assert_true(run.pick_choice(2))
	assert_eq(run.incense, tea_incense + 6)
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(run, "门槛") >= 0, true)
	assert_eq(_open_index(run, "出巷"), -1)
	assert_true(run.travel(_open_index(run, "门槛")))
	assert_true(run.pick_choice(2))
	assert_eq(_open_index(run, "出巷") >= 0, true)
	assert_true(run.travel(_open_index(run, "出巷")))
	assert_eq(run.run_phase, RunSession.PHASE_EVENT)
	assert_true(run.pick_choice(0))
	assert_eq(run.run_phase, RunSession.PHASE_DONE)
	assert_eq(str(run.snapshot()["result"]), "victory")


func test_new_cards_resolve_from_effects() -> void:
	var ward: CardData = JsonLoader.load_card("res://data/cards/card_ink_ward.json")
	assert_eq(ward.card_name, "青墨符")
	assert_true(CardText.describe_card(ward).find("护体 6") >= 0)
	assert_true(CardText.describe_card(ward).find("抽 1 张") >= 0)
	var lamp: CardData = JsonLoader.load_card("res://data/cards/card_river_lamp.json")
	assert_true(CardText.describe_card(lamp).find("伤害 5") >= 0)
	assert_true(CardText.describe_card(lamp).find("脆弱 1") >= 0)
	var seal: CardData = JsonLoader.load_card("res://data/cards/card_dispel_sha.json")
	assert_eq(seal.sha_delta, -1)
	assert_eq(CardText.sha_line(seal), "煞-1")
	assert_true(CardText.describe_card(seal).find("煞") >= 0)
	var boat: CardData = JsonLoader.load_card("res://data/cards/card_paper_boat.json")
	assert_true(CardText.describe_card(boat).find("伤害 4") >= 0)
	assert_true(CardText.describe_card(boat).find("护体 4") >= 0)
	var pole: CardData = JsonLoader.load_card("res://data/cards/card_bamboo_pole.json")
	assert_eq(pole.card_name, "竹篙")
	assert_eq(CardText.describe_card(pole), "伤害 8")
	var umbrella: CardData = JsonLoader.load_card("res://data/cards/card_oil_paper.json")
	assert_eq(CardText.describe_card(umbrella), "护体 9")
	assert_eq(umbrella.yang_cost, 2)
	var wave: CardData = JsonLoader.load_card("res://data/cards/card_weak_wave.json")
	assert_true(CardText.describe_card(wave).find("虚弱 2") >= 0)
	var gather: CardData = JsonLoader.load_card("res://data/cards/card_gather_sha.json")
	assert_true(CardText.describe_card(gather).find("煞气 +3") >= 0)
	assert_true(CardText.describe_card(gather).find("脆弱 1") >= 0)
	var book: CardData = JsonLoader.load_card("res://data/cards/card_storybook.json")
	assert_eq(book.card_name, "话本")
	assert_eq(book.yang_cost, 2)
	assert_eq(CardText.describe_card(book), "抽 3 张")
	var gavel: CardData = JsonLoader.load_card("res://data/cards/card_gavel.json")
	assert_true(CardText.describe_card(gavel).find("易伤 2") >= 0)
	var bundle: CardData = JsonLoader.load_card("res://data/cards/card_bundle.json")
	assert_eq(bundle.sha_delta, 0)
	assert_true(CardText.describe_card(bundle).find("护体 5") >= 0)
	assert_true(CardText.describe_card(bundle).find("煞气 +1") >= 0)
	var serial: CardData = JsonLoader.load_card("res://data/cards/card_serial.json")
	assert_eq(serial.card_name, "连台")
	assert_eq(CardText.describe_card(serial), "伤害 9")


func test_storytelling_is_optional_and_can_start_a_fight() -> void:
	var run: RunSession = RunSession.new()
	run.start_fight(1)
	assert_true(run.travel(_open_index(run, "河埠")))
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	assert_true(run.travel(_open_index(run, "芦席")))
	assert_true(run.pick_choice(2))
	assert_true(run.travel(_open_index(run, "渡口")))
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	assert_eq(_open_index(run, "茶棚") >= 0, true)
	assert_eq(_open_index(run, "说书") >= 0, true)
	assert_eq(_open_index(run, "出巷"), -1)
	assert_true(run.travel(_open_index(run, "说书")))
	assert_eq(str((run.snapshot()["event"] as Dictionary)["title"]), "说书")
	assert_true(run.pick_choice(2))
	assert_eq(run.run_phase, RunSession.PHASE_FIGHT)
	var peddler: Dictionary = run.snapshot()["enemy"]
	assert_eq(str(peddler["id"]), "enemy_peddler")
	assert_eq(str(peddler["name"]), "货郎")
	assert_eq(str(peddler["intent"]), "defend")
	assert_eq(int(peddler["intentValue"]), 11)
	assert_eq(int(peddler["maxHp"]), 33)
	run.state.enemies[0].hp = 0
	assert_true(run.end_player_turn())
	assert_true(run.choose_reward(0))
	assert_eq(run.run_phase, RunSession.PHASE_MAP)
	assert_eq(_open_index(run, "茶棚") >= 0, true)
	assert_eq(_open_index(run, "说书"), -1)


func _open_index(run: RunSession, node_name: String) -> int:
	var nodes: Array = (run.snapshot()["map"] as Dictionary)["nodes"]
	for i in nodes.size():
		var node: Dictionary = nodes[i]
		if str(node["name"]) == node_name and str(node["state"]) == "open":
			return int(node["key"]) - 1
	return -1
