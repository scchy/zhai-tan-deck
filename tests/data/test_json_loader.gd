extends GutTest


func test_loads_fire_talisman_from_sample_json() -> void:
	var card: CardData = JsonLoader.load_card("res://data/cards/card_fire_talisman.json")
	assert_not_null(card)
	assert_eq(card.id, "card_fire_talisman")
	assert_eq(card.card_name, "朱砂火符")
	assert_eq(card.faction, "wulei")
	assert_eq(card.yang_cost, 1)
	assert_eq(card.sha_delta, 1)
	assert_eq(card.effects.size(), 2)
	assert_eq(card.effects[0].effect_type, EffectSpec.TYPE_DAMAGE)
	assert_eq(card.effects[0].value, 6)
	assert_eq(card.effects[0].target, EffectSpec.TARGET_SELECTED_ENEMY)
	assert_eq(card.effects[1].effect_type, EffectSpec.TYPE_APPLY_STATUS)
	assert_eq(card.effects[1].status_id, "burn")
	assert_eq(card.effects[1].value, 2)


func test_loads_every_sample_card() -> void:
	var cards: Array[CardData] = JsonLoader.load_cards_from_dir("res://data/cards")
	assert_eq(cards.size(), 50)
	var ids: Array[String] = []
	for i in cards.size():
		ids.append(cards[i].id)
	assert_true(ids.has("card_fire_talisman"))
	assert_true(ids.has("card_yellow_paper_armor"))
	assert_true(ids.has("card_draw_lots"))
	assert_true(ids.has("card_burn_incense"))
	assert_true(ids.has("card_summon_doll"))
	assert_true(ids.has("card_sacrifice_paper"))
	assert_true(ids.has("card_invite_wulei"))
	assert_true(ids.has("card_ink_ward"))
	assert_true(ids.has("card_river_lamp"))
	assert_true(ids.has("card_dispel_sha"))
	assert_true(ids.has("card_paper_boat"))
	assert_true(ids.has("card_bamboo_pole"))
	assert_true(ids.has("card_oil_paper"))
	assert_true(ids.has("card_weak_wave"))
	assert_true(ids.has("card_gather_sha"))
	assert_true(ids.has("card_storybook"))
	assert_true(ids.has("card_gavel"))
	assert_true(ids.has("card_bundle"))
	assert_true(ids.has("card_serial"))
	assert_true(ids.has("card_gong"))
	assert_true(ids.has("card_cast_net"))
	assert_true(ids.has("card_face_paint"))
	assert_true(ids.has("card_mend_net"))
	assert_true(ids.has("card_opera_shout"))
	assert_true(ids.has("card_loud_gong"))
	assert_true(ids.has("card_dried_fish"))
	assert_true(ids.has("card_bronze_gong"))
	assert_true(ids.has("card_salt_fish"))
	assert_true(ids.has("card_interlude"))
	assert_true(ids.has("card_road_pass"))
	assert_true(ids.has("card_door_nail"))
	assert_true(ids.has("card_send_off"))
	assert_true(ids.has("card_return_lamp"))
	assert_true(ids.has("card_seal_strip"))
	assert_true(ids.has("card_rain_hat"))
	assert_true(ids.has("card_willow_wand"))
	assert_true(ids.has("card_catkin"))
	assert_true(ids.has("card_mat_weave"))
	assert_true(ids.has("card_cloth_shoe"))
	assert_true(ids.has("card_stone_step"))
	assert_true(ids.has("card_see_guest"))
	assert_true(ids.has("card_shoe_thread"))
	assert_true(ids.has("card_paper_lantern"))
	assert_true(ids.has("card_lamp_spark"))
	assert_true(ids.has("card_stub_candle"))
	assert_true(ids.has("card_guide_light"))
	assert_true(ids.has("card_rice_cake"))
	assert_true(ids.has("card_kindling"))
	assert_true(ids.has("card_hearth_ash"))
	assert_true(ids.has("card_hot_broth"))


func test_loads_paper_doll_enemy() -> void:
	var enemy: EnemyData = JsonLoader.load_enemy("res://data/enemies/enemy_paper_doll.json")
	assert_not_null(enemy)
	assert_eq(enemy.id, "enemy_paper_doll")
	assert_eq(enemy.display_name, "纸扎童子")
	assert_eq(enemy.max_hp, 30)
	assert_eq(enemy.attack_damage, 7)
	assert_eq(enemy.defend_block, 6)
	assert_eq(enemy.intent_pattern.size(), 2)
	assert_eq(enemy.intent_pattern[0], EnemyData.INTENT_ATTACK)
	assert_eq(enemy.intent_pattern[1], EnemyData.INTENT_DEFEND)


func test_missing_file_returns_null() -> void:
	var card: CardData = JsonLoader.load_card("res://data/cards/does_not_exist.json")
	assert_null(card)


func test_invalid_json_returns_null() -> void:
	var path: String = _write_user_file("bad_card.json", "{ this is not json")
	var card: CardData = JsonLoader.load_card(path)
	assert_null(card)


func test_missing_id_returns_null() -> void:
	var data: Dictionary = {
		"name": "无名",
		"faction": "folk",
		"yang_cost": 1,
		"effects": [],
	}
	assert_null(JsonLoader.card_from_dict(data, "missing-id"))


func test_unknown_effect_type_returns_null() -> void:
	var data: Dictionary = {
		"id": "card_bad",
		"name": "坏牌",
		"faction": "folk",
		"yang_cost": 1,
		"effects": [{"type": "explode", "value": 1}],
	}
	assert_null(JsonLoader.card_from_dict(data, "bad-effect"))


func test_damage_missing_target_returns_null() -> void:
	var data: Dictionary = {
		"id": "card_no_target",
		"name": "无的",
		"faction": "folk",
		"yang_cost": 1,
		"effects": [{"type": "damage", "value": 3}],
	}
	assert_null(JsonLoader.card_from_dict(data, "no-target"))


func test_fractional_cost_returns_null() -> void:
	var data: Dictionary = {
		"id": "card_half",
		"name": "半费",
		"faction": "folk",
		"yang_cost": 1.5,
		"effects": [],
	}
	assert_null(JsonLoader.card_from_dict(data, "half-cost"))


func test_unknown_intent_returns_null() -> void:
	var data: Dictionary = {
		"id": "enemy_bad",
		"name": "坏精",
		"max_hp": 10,
		"attack_damage": 1,
		"defend_block": 1,
		"intent_pattern": ["stare"],
	}
	assert_null(JsonLoader.enemy_from_dict(data, "bad-intent"))


func test_sha_delta_defaults_to_zero() -> void:
	var data: Dictionary = {
		"id": "card_plain",
		"name": "素符",
		"faction": "folk",
		"yang_cost": 0,
		"effects": [],
	}
	var card: CardData = JsonLoader.card_from_dict(data, "plain")
	assert_not_null(card)
	assert_eq(card.sha_delta, 0)
	assert_eq(card.effects.size(), 0)


func test_clone_copies_effects_without_sharing() -> void:
	var card: CardData = JsonLoader.load_card("res://data/cards/card_fire_talisman.json")
	var copy: CardData = card.clone()
	copy.effects[0].value = 99
	copy.yang_cost = 9
	assert_eq(card.effects[0].value, 6)
	assert_eq(card.yang_cost, 1)


func _write_user_file(file_name: String, contents: String) -> String:
	var path: String = "user://%s" % file_name
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	assert_not_null(file, "temp file should open")
	file.store_string(contents)
	file.close()
	return path
