class_name JsonLoader
extends RefCounted

## Loads card and enemy JSON into Resource models.
## A missing field or an unknown effect/intent pushes an error and returns null.


static func load_card(path: String) -> CardData:
	var data: Variant = _read_object(path)
	if data == null:
		return null
	return card_from_dict(data as Dictionary, path)


static func load_enemy(path: String) -> EnemyData:
	var data: Variant = _read_object(path)
	if data == null:
		return null
	return enemy_from_dict(data as Dictionary, path)


static func load_cards_from_dir(dir_path: String) -> Array[CardData]:
	var cards: Array[CardData] = []
	var files: PackedStringArray = _list_json(dir_path)
	for i in files.size():
		var card: CardData = load_card(dir_path.path_join(files[i]))
		if card == null:
			continue
		cards.append(card)
	return cards


static func load_enemies_from_dir(dir_path: String) -> Array[EnemyData]:
	var enemies: Array[EnemyData] = []
	var files: PackedStringArray = _list_json(dir_path)
	for i in files.size():
		var enemy: EnemyData = load_enemy(dir_path.path_join(files[i]))
		if enemy == null:
			continue
		enemies.append(enemy)
	return enemies


static func card_from_dict(data: Dictionary, context: String = "card") -> CardData:
	var id_raw: Variant = JsonReader.require_string(data, "id", context)
	if id_raw == null:
		return null
	var card_id: String = str(id_raw)
	var ctx: String = "card '%s'" % card_id
	var name_raw: Variant = JsonReader.require_string(data, "name", ctx)
	if name_raw == null:
		return null
	var faction_raw: Variant = JsonReader.require_string(data, "faction", ctx)
	if faction_raw == null:
		return null
	var cost_raw: Variant = JsonReader.require_int(data, "yang_cost", ctx)
	if cost_raw == null:
		return null
	var cost: int = int(cost_raw)
	if cost < 0:
		push_error("%s yang_cost must be >= 0" % ctx)
		return null
	var sha_raw: Variant = JsonReader.optional_int(data, "sha_delta", 0, ctx)
	if sha_raw == null:
		return null
	if not data.has("effects"):
		push_error("%s missing field 'effects'" % ctx)
		return null
	var effects_raw: Variant = data["effects"]
	if typeof(effects_raw) != TYPE_ARRAY:
		push_error("%s field 'effects' must be an array" % ctx)
		return null
	var effects_array: Array = effects_raw as Array
	var specs: Array[EffectSpec] = []
	for i in effects_array.size():
		var entry: Variant = effects_array[i]
		if typeof(entry) != TYPE_DICTIONARY:
			push_error("%s effect %d must be an object" % [ctx, i])
			return null
		var spec: EffectSpec = effect_from_dict(entry as Dictionary, ctx, i)
		if spec == null:
			return null
		specs.append(spec)
	var card: CardData = CardData.new()
	card.id = card_id
	card.card_name = str(name_raw)
	card.faction = str(faction_raw)
	card.yang_cost = cost
	card.sha_delta = int(sha_raw)
	card.effects = specs
	return card


static func effect_from_dict(data: Dictionary, context: String, index: int) -> EffectSpec:
	var ctx: String = "%s effect %d" % [context, index]
	var type_raw: Variant = JsonReader.require_string(data, "type", ctx)
	if type_raw == null:
		return null
	var effect_type: String = str(type_raw)
	if not EffectSpec.is_known_type(effect_type):
		push_error("%s unknown effect type '%s'" % [ctx, effect_type])
		return null
	var spec: EffectSpec = EffectSpec.new()
	spec.effect_type = effect_type
	if effect_type == EffectSpec.TYPE_DAMAGE or effect_type == EffectSpec.TYPE_BLOCK:
		if not _assign_non_negative(data, spec, ctx):
			return null
		if not _assign_target(data, spec, ctx):
			return null
	elif effect_type == EffectSpec.TYPE_DRAW:
		if not _assign_non_negative(data, spec, ctx):
			return null
	elif effect_type == EffectSpec.TYPE_MODIFY_SHA:
		var delta_raw: Variant = JsonReader.require_int(data, "value", ctx)
		if delta_raw == null:
			return null
		spec.value = int(delta_raw)
		spec.has_value = true
	elif effect_type == EffectSpec.TYPE_APPLY_STATUS:
		var status_raw: Variant = JsonReader.require_string(data, "status", ctx)
		if status_raw == null:
			return null
		spec.status_id = str(status_raw)
		var stacks_raw: Variant = JsonReader.require_int(data, "value", ctx)
		if stacks_raw == null:
			return null
		var stacks: int = int(stacks_raw)
		if stacks == 0:
			push_error("%s status stacks must be non-zero" % ctx)
			return null
		spec.value = stacks
		spec.has_value = true
		if not _assign_target(data, spec, ctx):
			return null
	elif effect_type == EffectSpec.TYPE_SUMMON_PAPER:
		var summon_id: Variant = JsonReader.require_string(data, "paper_id", ctx)
		if summon_id == null:
			return null
		spec.paper_id = str(summon_id)
	elif effect_type == EffectSpec.TYPE_SACRIFICE_PAPER:
		var count_raw: Variant = JsonReader.require_int(data, "value", ctx)
		if count_raw == null:
			return null
		var count: int = int(count_raw)
		if count <= 0:
			push_error("%s sacrifice count must be positive" % ctx)
			return null
		spec.value = count
		spec.has_value = true
		if data.has("paper_id"):
			var sacrifice_id: Variant = JsonReader.require_string(data, "paper_id", ctx)
			if sacrifice_id == null:
				return null
			spec.paper_id = str(sacrifice_id)
	elif effect_type == EffectSpec.TYPE_INVOKE_DEITY:
		var deity_raw: Variant = JsonReader.require_string(data, "deity_id", ctx)
		if deity_raw == null:
			return null
		spec.deity_id = str(deity_raw)
	else:
		push_error("%s unknown effect type '%s'" % [ctx, effect_type])
		return null
	return spec


static func enemy_from_dict(data: Dictionary, context: String = "enemy") -> EnemyData:
	var id_raw: Variant = JsonReader.require_string(data, "id", context)
	if id_raw == null:
		return null
	var enemy_id: String = str(id_raw)
	var ctx: String = "enemy '%s'" % enemy_id
	var name_raw: Variant = JsonReader.require_string(data, "name", ctx)
	if name_raw == null:
		return null
	var hp_raw: Variant = JsonReader.require_int(data, "max_hp", ctx)
	if hp_raw == null:
		return null
	var max_hp: int = int(hp_raw)
	if max_hp <= 0:
		push_error("%s max_hp must be positive" % ctx)
		return null
	var attack_raw: Variant = JsonReader.require_int(data, "attack_damage", ctx)
	if attack_raw == null:
		return null
	var attack_damage: int = int(attack_raw)
	if attack_damage < 0:
		push_error("%s attack_damage must be >= 0" % ctx)
		return null
	var block_raw: Variant = JsonReader.require_int(data, "defend_block", ctx)
	if block_raw == null:
		return null
	var defend_block: int = int(block_raw)
	if defend_block < 0:
		push_error("%s defend_block must be >= 0" % ctx)
		return null
	if not data.has("intent_pattern"):
		push_error("%s missing field 'intent_pattern'" % ctx)
		return null
	var pattern_raw: Variant = data["intent_pattern"]
	if typeof(pattern_raw) != TYPE_ARRAY:
		push_error("%s field 'intent_pattern' must be an array" % ctx)
		return null
	var pattern_array: Array = pattern_raw as Array
	if pattern_array.is_empty():
		push_error("%s intent_pattern must not be empty" % ctx)
		return null
	var pattern: Array[String] = []
	for i in pattern_array.size():
		var entry: Variant = pattern_array[i]
		if typeof(entry) != TYPE_STRING:
			push_error("%s intent %d must be a string" % [ctx, i])
			return null
		var intent: String = entry as String
		if not EnemyData.is_known_intent(intent):
			push_error("%s unknown intent '%s'" % [ctx, intent])
			return null
		pattern.append(intent)
	var enemy: EnemyData = EnemyData.new()
	enemy.id = enemy_id
	enemy.display_name = str(name_raw)
	enemy.max_hp = max_hp
	enemy.attack_damage = attack_damage
	enemy.defend_block = defend_block
	enemy.intent_pattern = pattern
	return enemy


static func _assign_non_negative(data: Dictionary, spec: EffectSpec, context: String) -> bool:
	var raw: Variant = JsonReader.require_int(data, "value", context)
	if raw == null:
		return false
	var number: int = int(raw)
	if number < 0:
		push_error("%s value must be >= 0" % context)
		return false
	spec.value = number
	spec.has_value = true
	return true


static func _assign_target(data: Dictionary, spec: EffectSpec, context: String) -> bool:
	var raw: Variant = JsonReader.require_string(data, "target", context)
	if raw == null:
		return false
	var target_name: String = str(raw)
	if not EffectSpec.is_known_target(target_name):
		push_error("%s unknown target '%s'" % [context, target_name])
		return false
	spec.target = target_name
	return true


static func _read_object(path: String) -> Variant:
	if path.is_empty():
		push_error("JsonLoader: empty path")
		return null
	if not FileAccess.file_exists(path):
		push_error("JsonLoader: file not found '%s'" % path)
		return null
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("JsonLoader: cannot open '%s'" % path)
		return null
	var text: String = file.get_as_text()
	file.close()
	var parser: JSON = JSON.new()
	var err: int = parser.parse(text)
	if err != OK:
		push_error("JsonLoader: invalid JSON '%s': %s" % [path, parser.get_error_message()])
		return null
	var parsed: Variant = parser.data
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("JsonLoader: root must be an object '%s'" % path)
		return null
	return parsed


static func _list_json(dir_path: String) -> PackedStringArray:
	var found: PackedStringArray = PackedStringArray()
	if dir_path.is_empty() or DirAccess.open(dir_path) == null:
		push_error("JsonLoader: cannot open directory '%s'" % dir_path)
		return found
	var files: PackedStringArray = DirAccess.get_files_at(dir_path)
	files.sort()
	for i in files.size():
		var file_name: String = files[i]
		if file_name.ends_with(".json"):
			found.append(file_name)
	return found
