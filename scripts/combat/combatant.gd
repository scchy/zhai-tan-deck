class_name Combatant
extends RefCounted

## A player or an enemy inside a battle. Status stacks live here; damage math does not.

const STATUS_BURN: String = "burn"
const STATUS_WEAK: String = "weak"
const STATUS_VULNERABLE: String = "vulnerable"
const STATUS_FRAIL: String = "frail"

var id: String = ""
var display_name: String = ""
var hp: int = 0
var max_hp: int = 0
var block: int = 0
var statuses: Dictionary = {}
var intent_pattern: Array[String] = []
var intent_index: int = 0
var attack_damage: int = 0
var defend_block: int = 0
var is_player: bool = false


func get_status(status_id: String) -> int:
	if not statuses.has(status_id):
		return 0
	return int(statuses[status_id])


func add_status(status_id: String, stacks: int) -> int:
	if status_id.is_empty():
		push_error("Combatant.add_status: empty status id")
		return 0
	var updated: int = get_status(status_id) + stacks
	if updated <= 0:
		statuses.erase(status_id)
		return 0
	statuses[status_id] = updated
	return updated


func decay_status(status_id: String) -> void:
	if get_status(status_id) > 0:
		add_status(status_id, -1)
