extends GutTest

const Factory = preload("res://tests/helpers/combat_factory.gd")


func test_draw_moves_cards_into_hand() -> void:
	var deck: DeckManager = _deck_of(["a", "b", "c"], 7)
	var drawn: Array[CardData] = deck.draw(2)
	assert_eq(drawn.size(), 2)
	assert_eq(deck.hand.size(), 2)
	assert_eq(deck.draw_pile.size(), 1)
	assert_eq(deck.hand[0].id, drawn[0].id)


func test_same_seed_shuffles_the_same_way() -> void:
	var first: DeckManager = _deck_of(["a", "b", "c"], 42)
	var second: DeckManager = _deck_of(["a", "b", "c"], 42)
	var left: Array[CardData] = first.draw(3)
	var right: Array[CardData] = second.draw(3)
	assert_eq(left.size(), 3)
	assert_eq(left[0].id, right[0].id)
	assert_eq(left[1].id, right[1].id)
	assert_eq(left[2].id, right[2].id)


func test_draw_recycles_discard() -> void:
	var deck: DeckManager = _deck_of(["a", "b"], 3)
	deck.draw(2)
	deck.discard_hand()
	assert_eq(deck.hand.size(), 0)
	assert_eq(deck.discard_pile.size(), 2)
	var drawn: Array[CardData] = deck.draw(2)
	assert_eq(drawn.size(), 2)
	assert_eq(deck.hand.size(), 2)
	assert_eq(deck.draw_pile.size(), 0)
	assert_eq(deck.discard_pile.size(), 0)


func test_negative_draw_is_rejected() -> void:
	var deck: DeckManager = _deck_of(["a"], 1)
	var drawn: Array[CardData] = deck.draw(-1)
	assert_eq(drawn.size(), 0)
	assert_eq(deck.draw_pile.size(), 1)
	assert_eq(deck.hand.size(), 0)


func test_discard_index_out_of_range_returns_null() -> void:
	var deck: DeckManager = _deck_of(["a"], 1)
	deck.draw(1)
	assert_null(deck.discard_from_hand(3))
	assert_eq(deck.hand.size(), 1)


func test_setup_rejects_null_card() -> void:
	var cards: Array[CardData] = []
	cards.append(null)
	var deck: DeckManager = DeckManager.new()
	assert_false(deck.setup(cards, 1))


func _deck_of(ids: Array[String], rng_seed: int) -> DeckManager:
	var cards: Array[CardData] = []
	for i in ids.size():
		cards.append(Factory.filler(str(ids[i])))
	var deck: DeckManager = DeckManager.new()
	assert_true(deck.setup(cards, rng_seed))
	return deck
