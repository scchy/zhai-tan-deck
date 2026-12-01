class_name CardCatalog
extends Node

## Autoload shell for the read-only card catalog.
## The singleton name is CardDBSingleton so it does not hide class_name CardDB.

var db: CardDB = CardDB.new()


func _ready() -> void:
	db.load_directory("res://data/cards")


func get_card(card_id: String) -> CardData:
	return db.get_card(card_id)


func has_card(card_id: String) -> bool:
	return db.has_card(card_id)


func card_ids() -> Array[String]:
	return db.card_ids()
