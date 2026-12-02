extends GutTest


func test_sample_cards_are_described_from_effects() -> void:
	var talisman: CardData = JsonLoader.load_card("res://data/cards/card_fire_talisman.json")
	var text: String = CardText.describe_card(talisman)
	assert_true(text.find("伤害 6") >= 0)
	assert_true(text.find("灼烧 2") >= 0)
	assert_eq(CardText.faction_name(talisman.faction), "五雷")
	assert_eq(CardText.sha_line(talisman), "煞+1")

	var armor: CardData = JsonLoader.load_card("res://data/cards/card_yellow_paper_armor.json")
	assert_eq(CardText.describe_card(armor), "护体 7")
	assert_eq(CardText.faction_name(armor.faction), "纸扎")
	assert_eq(CardText.sha_line(armor), "")

	var invite: CardData = JsonLoader.load_card("res://data/cards/card_invite_wulei.json")
	var invite_text: String = CardText.describe_card(invite)
	assert_true(invite_text.find("请五雷") >= 0)
	assert_true(invite_text.find("伤害 12") >= 0)


func test_unknown_effect_does_not_invent_a_line() -> void:
	var effect: EffectSpec = EffectSpec.new()
	effect.effect_type = "explode"
	effect.value = 4
	effect.has_value = true
	assert_eq(CardText.describe_effect(effect), "")


func test_empty_faction_returns_empty() -> void:
	assert_eq(CardText.faction_name(""), "")
