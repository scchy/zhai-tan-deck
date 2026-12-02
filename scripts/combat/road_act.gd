class_name RoadAct
extends RefCounted

## Hand-authored lane of a short run. Nodes point at enemy JSON.
## This does not resolve cards or spend 香火.

const KIND_START: String = "start"
const KIND_COMBAT: String = "combat"
const KIND_SHOP: String = "shop"
const KIND_EVENT: String = "event"
const KIND_END: String = "end"

var road_id: String = ""
var road_name: String = ""
var incense_start: int = 0
var order: Array[String] = []
var nodes: Dictionary = {}
var events_by_node: Dictionary = {}


func load_from_path(path: String) -> bool:
	if not FileAccess.file_exists(path):
		push_error("RoadAct: file not found '%s'" % path)
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("RoadAct: cannot open '%s'" % path)
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("RoadAct: invalid JSON '%s'" % path)
		return false
	return load_from_dict(parsed as Dictionary, path)


func load_from_dict(data: Dictionary, context: String) -> bool:
	order = []
	nodes = {}
	events_by_node = {}
	var id_raw: Variant = JsonReader.require_string(data, "id", context)
	if id_raw == null:
		return false
	var name_raw: Variant = JsonReader.require_string(data, "name", context)
	if name_raw == null:
		return false
	var incense_raw: Variant = JsonReader.require_int(data, "incense_start", context)
	if incense_raw == null:
		return false
	if int(incense_raw) < 0:
		push_error("%s incense_start must be >= 0" % context)
		return false
	if not data.has("nodes") or typeof(data["nodes"]) != TYPE_ARRAY:
		push_error("%s missing field 'nodes'" % context)
		return false
	road_id = str(id_raw)
	road_name = str(name_raw)
	incense_start = int(incense_raw)
	var listed: Array = data["nodes"] as Array
	if listed.is_empty():
		push_error("%s has no nodes" % context)
		return false
	var starts: int = 0
	for i in listed.size():
		var entry: Variant = listed[i]
		if typeof(entry) != TYPE_DICTIONARY:
			push_error("%s node %d must be an object" % [context, i])
			return false
		var node: Dictionary = _node_from_dict(entry as Dictionary, "%s node %d" % [context, i])
		if node.is_empty():
			return false
		var node_id: String = str(node["id"])
		if nodes.has(node_id):
			push_error("%s duplicate node '%s'" % [context, node_id])
			return false
		nodes[node_id] = node
		order.append(node_id)
		if str(node["kind"]) == KIND_START:
			starts += 1
	if starts != 1:
		push_error("%s must have exactly one start node" % context)
		return false
	for i in order.size():
		var current: Dictionary = nodes[order[i]]
		var next_ids: Array = current["next"]
		for n in next_ids.size():
			var next_id: String = str(next_ids[n])
			if not nodes.has(next_id):
				push_error("%s node '%s' points at missing '%s'" % [context, str(current["id"]), next_id])
				return false
		if str(current["kind"]) == KIND_COMBAT:
			var enemy: EnemyData = JsonLoader.load_enemy(str(current["enemy"]))
			if enemy == null:
				return false
			current["enemyName"] = enemy.display_name
			nodes[str(current["id"])] = current
		elif str(current["kind"]) == KIND_EVENT:
			var loaded: RoadEvent = RoadEvent.new()
			if not loaded.load_from_path(str(current["event"])):
				return false
			events_by_node[str(current["id"])] = loaded
	return true


func start_id() -> String:
	for i in order.size():
		var node: Dictionary = nodes[order[i]]
		if str(node["kind"]) == KIND_START:
			return str(node["id"])
	return ""


func event_for(node_id: String) -> RoadEvent:
	if not events_by_node.has(node_id):
		push_error("RoadAct: node '%s' has no event" % node_id)
		return null
	return events_by_node[node_id] as RoadEvent


func node(node_id: String) -> Dictionary:
	if not nodes.has(node_id):
		push_error("RoadAct: missing node '%s'" % node_id)
		return {}
	return nodes[node_id]


func _node_from_dict(data: Dictionary, context: String) -> Dictionary:
	var id_raw: Variant = JsonReader.require_string(data, "id", context)
	var name_raw: Variant = JsonReader.require_string(data, "name", context)
	var kind_raw: Variant = JsonReader.require_string(data, "kind", context)
	var column_raw: Variant = JsonReader.require_int(data, "column", context)
	var row_raw: Variant = JsonReader.require_int(data, "row", context)
	if id_raw == null or name_raw == null or kind_raw == null or column_raw == null or row_raw == null:
		return {}
	var kind: String = str(kind_raw)
	if kind != KIND_START and kind != KIND_COMBAT and kind != KIND_SHOP and kind != KIND_EVENT and kind != KIND_END:
		push_error("%s unknown kind '%s'" % [context, kind])
		return {}
	if int(column_raw) < 0 or int(row_raw) < 0:
		push_error("%s column and row must be >= 0" % context)
		return {}
	if not data.has("next") or typeof(data["next"]) != TYPE_ARRAY:
		push_error("%s missing field 'next'" % context)
		return {}
	var next_ids: Array[String] = []
	var next_raw: Array = data["next"] as Array
	for i in next_raw.size():
		if typeof(next_raw[i]) != TYPE_STRING or str(next_raw[i]).is_empty():
			push_error("%s next %d must be a non-empty string" % [context, i])
			return {}
		next_ids.append(str(next_raw[i]))
	var enemy_path: String = ""
	var event_path: String = ""
	if kind == KIND_COMBAT:
		var enemy_raw: Variant = JsonReader.require_string(data, "enemy", context)
		if enemy_raw == null:
			return {}
		enemy_path = str(enemy_raw)
	elif kind == KIND_EVENT:
		var event_raw: Variant = JsonReader.require_string(data, "event", context)
		if event_raw == null:
			return {}
		event_path = str(event_raw)
	var incense_raw: Variant = JsonReader.optional_int(data, "incense", 0, context)
	if incense_raw == null:
		return {}
	if int(incense_raw) < 0:
		push_error("%s incense must be >= 0" % context)
		return {}
	var node: Dictionary = {}
	node["id"] = str(id_raw)
	node["name"] = str(name_raw)
	node["kind"] = kind
	node["column"] = int(column_raw)
	node["row"] = int(row_raw)
	node["enemy"] = enemy_path
	node["enemyName"] = ""
	node["event"] = event_path
	node["incense"] = int(incense_raw)
	node["next"] = next_ids
	return node
