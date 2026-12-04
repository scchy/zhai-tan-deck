extends GutTest


func test_directory_load_is_read_only_via_clones() -> void:
	var db: CardDB = CardDB.new()
	var loaded: int = db.load_directory("res://data/cards")
	assert_eq(loaded, 11)
	assert_true(db.has_card("card_fire_talisman"))
	var first: CardData = db.get_card("card_fire_talisman")
	first.yang_cost = 99
	first.card_name = "改过"
	var second: CardData = db.get_card("card_fire_talisman")
	assert_eq(second.yang_cost, 1)
	assert_eq(second.card_name, "朱砂火符")
	assert_eq(second.effects.size(), 2)


func test_unknown_card_returns_null() -> void:
	var db: CardDB = CardDB.new()
	db.load_directory("res://data/cards")
	assert_null(db.get_card("card_missing"))
	assert_false(db.has_card("card_missing"))


func test_missing_directory_loads_nothing() -> void:
	var db: CardDB = CardDB.new()
	var loaded: int = db.load_directory("res://data/cards/missing_dir")
	assert_eq(loaded, 0)
	assert_eq(db.card_ids().size(), 0)


func test_duplicate_id_is_rejected() -> void:
	var dir_path: String = "user://carddb_dup"
	_reset_user_dir(dir_path)
	_write(dir_path, "one.json", _card_json("card_same", "甲"))
	_write(dir_path, "two.json", _card_json("card_same", "乙"))
	var db: CardDB = CardDB.new()
	var loaded: int = db.load_directory(dir_path)
	assert_eq(loaded, 1)
	assert_true(db.has_card("card_same"))


func test_autoload_catalogs_sample_cards() -> void:
	var node: CardCatalog = get_node("/root/CardDBSingleton") as CardCatalog
	assert_not_null(node)
	assert_true(node.has_card("card_draw_lots"))
	var card: CardData = node.get_card("card_burn_incense")
	assert_eq(card.card_name, "焚香")
	assert_eq(card.effects[0].effect_type, EffectSpec.TYPE_MODIFY_SHA)


func _card_json(card_id: String, card_name: String) -> String:
	return '{"id":"%s","name":"%s","faction":"folk","yang_cost":0,"effects":[]}' % [card_id, card_name]


func _reset_user_dir(dir_path: String) -> void:
	var root: DirAccess = DirAccess.open("user://")
	assert_not_null(root)
	var folder: String = dir_path.trim_prefix("user://")
	if root.dir_exists(folder):
		var nested: DirAccess = DirAccess.open(dir_path)
		assert_not_null(nested)
		var files: PackedStringArray = nested.get_files()
		for i in files.size():
			nested.remove(files[i])
	else:
		var made: int = root.make_dir(folder)
		assert_eq(made, OK)


func _write(dir_path: String, file_name: String, contents: String) -> void:
	var file: FileAccess = FileAccess.open(dir_path.path_join(file_name), FileAccess.WRITE)
	assert_not_null(file)
	file.store_string(contents)
	file.close()
