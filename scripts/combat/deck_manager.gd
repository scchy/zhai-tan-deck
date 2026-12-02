class_name DeckManager
extends RefCounted

## Draw, hand, and discard piles. No scene-tree or UI dependency.

signal deck_shuffled
signal cards_drawn(cards: Array[CardData])
signal card_discarded(card: CardData)
signal hand_discarded(cards: Array[CardData])

var draw_pile: Array[CardData] = []
var hand: Array[CardData] = []
var discard_pile: Array[CardData] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func setup(cards: Array[CardData], rng_seed: int) -> bool:
	draw_pile = []
	hand = []
	discard_pile = []
	rng = RandomNumberGenerator.new()
	if rng_seed == 0:
		rng.randomize()
	else:
		rng.seed = rng_seed
	var cloned: Array[CardData] = []
	for i in cards.size():
		var card: CardData = cards[i]
		if card == null:
			push_error("DeckManager.setup: null card")
			return false
		cloned.append(card.clone())
	draw_pile = cloned
	_shuffle(draw_pile)
	return true


func draw(count: int) -> Array[CardData]:
	var drawn: Array[CardData] = []
	if count < 0:
		push_error("DeckManager.draw: count must be >= 0")
		return drawn
	var drawn_count: int = 0
	while drawn_count < count:
		if draw_pile.is_empty():
			if discard_pile.is_empty():
				break
			_recycle_discard()
		if draw_pile.is_empty():
			break
		var card: CardData = draw_pile.pop_back()
		hand.append(card)
		drawn.append(card)
		drawn_count += 1
	if not drawn.is_empty():
		cards_drawn.emit(drawn)
	return drawn


func discard_from_hand(index: int) -> CardData:
	if index < 0 or index >= hand.size():
		push_error("DeckManager.discard_from_hand: index %d out of range" % index)
		return null
	var card: CardData = hand.pop_at(index)
	discard_pile.append(card)
	card_discarded.emit(card)
	return card


func discard_hand() -> Array[CardData]:
	var discarded: Array[CardData] = []
	while not hand.is_empty():
		var card: CardData = hand.pop_back()
		discard_pile.append(card)
		discarded.append(card)
	if not discarded.is_empty():
		hand_discarded.emit(discarded)
	return discarded


func _recycle_discard() -> void:
	var recycled: Array[CardData] = []
	for i in discard_pile.size():
		recycled.append(discard_pile[i])
	discard_pile.clear()
	draw_pile = recycled
	_shuffle(draw_pile)


func _shuffle(pile: Array[CardData]) -> void:
	var last: int = pile.size() - 1
	while last > 0:
		var swap_index: int = rng.randi_range(0, last)
		var tmp: CardData = pile[last]
		pile[last] = pile[swap_index]
		pile[swap_index] = tmp
		last -= 1
	deck_shuffled.emit()
