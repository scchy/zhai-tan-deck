class_name CardDB
extends RefCounted

## Read-only card catalog. get_card returns a clone so callers cannot edit the stored definition.
## Registered through CardDBSingleton because Godot forbids a class_name that matches an autoload name.


var _by_id: Dictionary = {}


func load_directory(dir_path: String) -> int:
	_by_id.clear()
	var cards: Array[CardData] = JsonLoader.load_cards_from_dir(dir_path)
	var loaded: int = 0
	for i in cards.size():
		var card: CardData = cards[i]
		if _by_id.has(card.id):
			push_error("CardDB: duplicate card id '%s'" % card.id)
			continue
		_by_id[card.id] = card
		loaded += 1
	return loaded


func has_card(card_id: String) -> bool:
	return _by_id.has(card_id)


func get_card(card_id: String) -> CardData:
	if not _by_id.has(card_id):
		push_error("CardDB: unknown card '%s'" % card_id)
		return null
	var stored: Variant = _by_id[card_id]
	if typeof(stored) != TYPE_OBJECT or not (stored is CardData):
		push_error("CardDB: stored value for '%s' is not a CardData" % card_id)
		return null
	var card: CardData = stored as CardData
	return card.clone()


func card_ids() -> Array[String]:
	var ids: Array[String] = []
	var keys: Array = _by_id.keys()
	for i in keys.size():
		ids.append(str(keys[i]))
	ids.sort()
	return ids
