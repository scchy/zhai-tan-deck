class_name JsonReader
extends RefCounted

## Strict helpers for JSON objects. Missing or mistyped fields push_error and return null.
## Callers must test the returned Variant against null before casting. Zero is a valid int.


static func require_string(data: Dictionary, key: String, context: String) -> Variant:
	if not data.has(key):
		push_error("%s missing field '%s'" % [context, key])
		return null
	var raw: Variant = data[key]
	if typeof(raw) != TYPE_STRING:
		push_error("%s field '%s' must be a string" % [context, key])
		return null
	var text: String = raw as String
	if text.is_empty():
		push_error("%s field '%s' must be non-empty" % [context, key])
		return null
	return text


static func require_int(data: Dictionary, key: String, context: String) -> Variant:
	if not data.has(key):
		push_error("%s missing field '%s'" % [context, key])
		return null
	return _read_int(data[key], context, key)


static func optional_int(data: Dictionary, key: String, default_value: int, context: String) -> Variant:
	if not data.has(key):
		return default_value
	return _read_int(data[key], context, key)


static func _read_int(raw: Variant, context: String, key: String) -> Variant:
	if typeof(raw) == TYPE_BOOL or (typeof(raw) != TYPE_INT and typeof(raw) != TYPE_FLOAT):
		push_error("%s field '%s' must be an integer" % [context, key])
		return null
	var as_float: float = float(raw)
	var as_int: int = int(as_float)
	if not is_equal_approx(float(as_int), as_float):
		push_error("%s field '%s' must be an integer" % [context, key])
		return null
	return as_int
