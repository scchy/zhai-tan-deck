class_name RoadEvent
extends RefCounted

## One hand-authored roadside encounter. Effects are data, not card-id branches.

const EFFECT_INCENSE: String = "incense"
const EFFECT_HEAL: String = "heal"
const EFFECT_DAMAGE: String = "damage"
const EFFECT_ADD: String = "add_card"
const EFFECT_REMOVE: String = "remove_card"
const EFFECT_TRANSFORM: String = "transform"
const EFFECT_STATUS: String = "status"
const EFFECT_FIGHT: String = "fight"
const EFFECT_FINISH: String = "finish"

var event_id: String = ""
var title: String = ""
var body: String = ""
var choices: Array[Dictionary] = []


func load_from_path(path: String) -> bool:
	if not FileAccess.file_exists(path):
		push_error("RoadEvent: file not found '%s'" % path)
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("RoadEvent: cannot open '%s'" % path)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("RoadEvent: invalid JSON '%s'" % path)
		return false
	return load_from_dict(parsed as Dictionary, path)


func load_from_dict(data: Dictionary, context: String) -> bool:
	choices = []
	var id_raw: Variant = JsonReader.require_string(data, "id", context)
	var name_raw: Variant = JsonReader.require_string(data, "name", context)
	var text_raw: Variant = JsonReader.require_string(data, "text", context)
	if id_raw == null or name_raw == null or text_raw == null:
		return false
	if not data.has("choices") or typeof(data["choices"]) != TYPE_ARRAY:
		push_error("%s missing field 'choices'" % context)
		return false
	var listed: Array = data["choices"] as Array
	if listed.size() < 2 or listed.size() > 3:
		push_error("%s must have 2 or 3 choices" % context)
		return false
	var built: Array[Dictionary] = []
	for i in listed.size():
		var entry: Variant = listed[i]
		if typeof(entry) != TYPE_DICTIONARY:
			push_error("%s choice %d must be an object" % [context, i])
			return false
		var choice: Dictionary = _choice_from_dict(entry as Dictionary, "%s choice %d" % [context, i])
		if choice.is_empty():
			return false
		built.append(choice)
	event_id = str(id_raw)
	title = str(name_raw)
	body = str(text_raw)
	choices = built
	return true


func _choice_from_dict(data: Dictionary, context: String) -> Dictionary:
	var label_raw: Variant = JsonReader.require_string(data, "label", context)
	var text_raw: Variant = JsonReader.require_string(data, "text", context)
	if label_raw == null or text_raw == null:
		return {}
	if not data.has("effects") or typeof(data["effects"]) != TYPE_ARRAY:
		push_error("%s missing field 'effects'" % context)
		return {}
	var effects: Array[Dictionary] = []
	var listed: Array = data["effects"] as Array
	for i in listed.size():
		var entry: Variant = listed[i]
		if typeof(entry) != TYPE_DICTIONARY:
			push_error("%s effect %d must be an object" % [context, i])
			return {}
		var effect: Dictionary = _effect_from_dict(entry as Dictionary, "%s effect %d" % [context, i])
		if effect.is_empty():
			return {}
		effects.append(effect)
	if _mixes_fight_and_finish(effects):
		push_error("%s cannot both fight and finish" % context)
		return {}
	var choice: Dictionary = {}
	choice["label"] = str(label_raw)
	choice["text"] = str(text_raw)
	choice["effects"] = effects
	return choice


func _effect_from_dict(data: Dictionary, context: String) -> Dictionary:
	var type_raw: Variant = JsonReader.require_string(data, "type", context)
	if type_raw == null:
		return {}
	var effect_type: String = str(type_raw)
	var effect: Dictionary = {}
	effect["type"] = effect_type
	if effect_type == EFFECT_INCENSE or effect_type == EFFECT_HEAL or effect_type == EFFECT_DAMAGE or effect_type == EFFECT_REMOVE:
		var value_raw: Variant = JsonReader.require_int(data, "value", context)
		if value_raw == null:
			return {}
		var amount: int = int(value_raw)
		if effect_type == EFFECT_INCENSE and amount == 0:
			push_error("%s incense value must not be 0" % context)
			return {}
		if effect_type != EFFECT_INCENSE and amount <= 0:
			push_error("%s value must be > 0" % context)
			return {}
		effect["value"] = amount
		return effect
	if effect_type == EFFECT_ADD or effect_type == EFFECT_TRANSFORM:
		var card_raw: Variant = JsonReader.require_string(data, "card", context)
		if card_raw == null:
			return {}
		effect["card"] = str(card_raw)
		return effect
	if effect_type == EFFECT_STATUS:
		var status_raw: Variant = JsonReader.require_string(data, "status", context)
		var stacks_raw: Variant = JsonReader.require_int(data, "value", context)
		if status_raw == null or stacks_raw == null:
			return {}
		var status_id: String = str(status_raw)
		if not _known_status(status_id):
			push_error("%s unknown status '%s'" % [context, status_id])
			return {}
		if int(stacks_raw) <= 0:
			push_error("%s status value must be > 0" % context)
			return {}
		effect["status"] = status_id
		effect["value"] = int(stacks_raw)
		return effect
	if effect_type == EFFECT_FINISH:
		return effect
	if effect_type == EFFECT_FIGHT:
		var enemy_raw: Variant = JsonReader.require_string(data, "enemy", context)
		if enemy_raw == null:
			return {}
		var enemy: EnemyData = JsonLoader.load_enemy(str(enemy_raw))
		if enemy == null:
			return {}
		effect["enemy"] = str(enemy_raw)
		effect["enemyName"] = enemy.display_name
		return effect
	push_error("%s unknown effect type '%s'" % [context, effect_type])
	return {}


func _mixes_fight_and_finish(effects: Array[Dictionary]) -> bool:
	var fighting: bool = false
	var finishing: bool = false
	for i in effects.size():
		var effect_type: String = str(effects[i]["type"])
		if effect_type == EFFECT_FIGHT:
			fighting = true
		elif effect_type == EFFECT_FINISH:
			finishing = true
	return fighting and finishing


func _known_status(status_id: String) -> bool:
	if status_id == Combatant.STATUS_BURN:
		return true
	if status_id == Combatant.STATUS_WEAK:
		return true
	if status_id == Combatant.STATUS_VULNERABLE:
		return true
	return status_id == Combatant.STATUS_FRAIL
