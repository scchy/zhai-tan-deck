class_name CombatScreen
extends Control

## Temporary playable shell. Forwards input into CombatState and paints its signals.
## The battle rules stay in the RefCounted core.

const LOG_LIMIT: int = 4
const FONT_PATH: String = "res://assets/fonts/ZhaiTanText-Regular.ttf"

var state: CombatState = null
var turn_label: Label
var enemy_name_label: Label
var enemy_hp_label: Label
var enemy_block_label: Label
var enemy_intent_label: Label
var enemy_status_label: Label
var player_hp_label: Label
var player_block_label: Label
var player_status_label: Label
var yang_label: Label
var sha_label: Label
var paper_label: Label
var log_label: Label
var hint_label: Label
var result_label: Label
var result_layer: CenterContainer
var end_turn_button: Button
var hand_box: HBoxContainer
var yang_pips: Array[Panel] = []
var sha_pips: Array[Panel] = []

var _catalog_ref: CardDB = null
var _log_lines: Array[String] = []
var _fight_serial: int = 1


func _ready() -> void:
	theme = _make_theme()
	_build_ui()
	_start_fight(1)


func play_hand_index(index: int) -> bool:
	if state == null:
		push_error("CombatScreen: no combat")
		return false
	var played: bool = state.play_card(index, 0)
	_refresh_view()
	return played


func end_player_turn() -> bool:
	if state == null:
		push_error("CombatScreen: no combat")
		return false
	var ended: bool = state.end_turn()
	_refresh_view()
	return ended


func restart_fight() -> void:
	_fight_serial += 1
	if _fight_serial > 100000:
		_fight_serial = 1
	_log_lines.clear()
	_start_fight(_fight_serial)


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key_event: InputEventKey = event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if key_event.keycode == KEY_ENTER or key_event.keycode == KEY_SPACE:
		end_player_turn()
		_mark_input_handled()
	elif key_event.keycode == KEY_R:
		restart_fight()
		_mark_input_handled()
	elif key_event.keycode >= KEY_1 and key_event.keycode <= KEY_9:
		var index: int = int(key_event.keycode) - int(KEY_1)
		if state != null and state.deck != null and index < state.deck.hand.size():
			play_hand_index(index)
			_mark_input_handled()


func _start_fight(rng_seed: int) -> void:
	if state != null:
		_unbind(state)
		state = null
	state = StarterEncounter.create_state(_catalog(), rng_seed)
	if state == null:
		push_error("CombatScreen: starter encounter failed")
		_log("战斗未能开始")
		_refresh_view()
		return
	_bind(state)
	_log("一局小戏开场")
	_refresh_view()


func _catalog() -> CardDB:
	if _catalog_ref != null:
		return _catalog_ref
	var singleton: Node = get_node_or_null("/root/CardDBSingleton")
	if singleton != null:
		var stored: Variant = singleton.get("db")
		if stored is CardDB:
			_catalog_ref = stored as CardDB
			return _catalog_ref
	var created: CardDB = CardDB.new()
	var loaded: int = created.load_directory("res://data/cards")
	if loaded <= 0:
		push_error("CombatScreen: card catalog is empty")
	_catalog_ref = created
	return _catalog_ref


func _bind(next: CombatState) -> void:
	next.card_played.connect(_on_card_played)
	next.card_rejected.connect(_on_card_rejected)
	next.damage_dealt.connect(_on_damage_dealt)
	next.block_gained.connect(_on_block_gained)
	next.status_applied.connect(_on_status_applied)
	next.burn_ticked.connect(_on_burn_ticked)
	next.sha_threshold_reached.connect(_on_sha_threshold)
	next.enemy_acted.connect(_on_enemy_acted)
	next.paper_summoned.connect(_on_paper_summoned)
	next.paper_sacrificed.connect(_on_paper_sacrificed)
	next.deity_invoked.connect(_on_deity_invoked)
	next.combat_ended.connect(_on_combat_ended)


func _unbind(old: CombatState) -> void:
	_disconnect(old.card_played, _on_card_played)
	_disconnect(old.card_rejected, _on_card_rejected)
	_disconnect(old.damage_dealt, _on_damage_dealt)
	_disconnect(old.block_gained, _on_block_gained)
	_disconnect(old.status_applied, _on_status_applied)
	_disconnect(old.burn_ticked, _on_burn_ticked)
	_disconnect(old.sha_threshold_reached, _on_sha_threshold)
	_disconnect(old.enemy_acted, _on_enemy_acted)
	_disconnect(old.paper_summoned, _on_paper_summoned)
	_disconnect(old.paper_sacrificed, _on_paper_sacrificed)
	_disconnect(old.deity_invoked, _on_deity_invoked)
	_disconnect(old.combat_ended, _on_combat_ended)


func _disconnect(bus: Signal, callback: Callable) -> void:
	if bus.is_connected(callback):
		bus.disconnect(callback)


func _on_card_played(card_id: String) -> void:
	_log("打出 %s" % _card_name(card_id))


func _on_card_rejected(card_id: String, reason: String) -> void:
	if reason == CombatState.REJECT_YANG:
		_log("阳气不足，未打出 %s" % _card_name(card_id))
	else:
		_log("未能打出 %s" % _card_name(card_id))


func _on_damage_dealt(target_id: String, _amount: int, hp_loss: int, _source_id: String) -> void:
	var name: String = _actor_name(target_id)
	if hp_loss <= 0:
		_log("%s 的护体挡下了攻势" % name)
	else:
		_log("%s 受到 %d 点伤害" % [name, hp_loss])


func _on_block_gained(target_id: String, amount: int) -> void:
	_log("%s 获得 %d 点护体" % [_actor_name(target_id), amount])


func _on_status_applied(target_id: String, status_id: String, stacks: int, _total: int) -> void:
	_log("%s 附上%s %d" % [_actor_name(target_id), CardText.status_name(status_id), stacks])


func _on_burn_ticked(target_id: String, amount: int) -> void:
	_log("%s 被灼烧灼去 %d 点" % [_actor_name(target_id), amount])


func _on_sha_threshold(threshold: int, current: int) -> void:
	_log("煞气触及 %d（当前 %d）" % [threshold, current])


func _on_enemy_acted(enemy_id: String, intent: String) -> void:
	var name: String = _actor_name(enemy_id)
	if intent == EnemyData.INTENT_ATTACK:
		_log("%s 发起攻击" % name)
	elif intent == EnemyData.INTENT_DEFEND:
		_log("%s 架起护体" % name)
	else:
		_log("%s 行动 %s" % [name, intent])


func _on_paper_summoned(_paper_id: String) -> void:
	_log("召来一个纸人")


func _on_paper_sacrificed(_paper_id: String, count: int) -> void:
	_log("焚去纸人 %d" % count)


func _on_deity_invoked(deity_id: String) -> void:
	_log("请到%s" % CardText.deity_name(deity_id))


func _on_combat_ended(victory: bool) -> void:
	if victory:
		_log("纸人散了")
	else:
		_log("阳气散尽")


func _refresh_view() -> void:
	_refresh_labels()
	_refresh_pips()
	_refresh_hand()
	_refresh_result()
	if log_label != null:
		log_label.text = "\n".join(_log_lines)


func _refresh_labels() -> void:
	var turn_number: int = 1
	var yang: int = 0
	var yang_max: int = StarterEncounter.MAX_YANG
	var sha: int = 0
	if state != null:
		turn_number = state.turn_number
		yang = state.yang_qi
		yang_max = state.max_yang_qi
		sha = state.sha_qi
	if turn_label != null:
		turn_label.text = "第 %d 回合" % turn_number
	if yang_label != null:
		yang_label.text = "阳气 %d/%d" % [yang, yang_max]
	if sha_label != null:
		sha_label.text = "煞气 %d/%d" % [sha, CombatState.SHA_MAX]
	if paper_label != null:
		paper_label.text = _paper_text()
	_refresh_enemy()
	_refresh_player()
	if end_turn_button != null:
		var can_end: bool = state != null and state.phase == CombatState.PHASE_PLAYER
		end_turn_button.disabled = not can_end


func _refresh_enemy() -> void:
	if enemy_name_label == null:
		return
	if state == null or state.enemies.is_empty():
		enemy_name_label.text = "无人登台"
		enemy_hp_label.text = "气血 --"
		enemy_block_label.text = "护体 --"
		enemy_intent_label.text = "意图 --"
		enemy_status_label.text = "状态 --"
		return
	var enemy: Combatant = state.enemies[state.selected_enemy_index]
	enemy_name_label.text = enemy.display_name
	enemy_hp_label.text = "气血 %d/%d" % [enemy.hp, enemy.max_hp]
	enemy_block_label.text = "护体 %d" % enemy.block
	enemy_intent_label.text = _intent_text(enemy)
	enemy_status_label.text = _status_text(enemy)
	if enemy.intent_pattern.is_empty():
		enemy_intent_label.add_theme_color_override("font_color", FolkPalette.INK)
	elif EnemyAI.peek_intent(enemy) == EnemyData.INTENT_DEFEND:
		enemy_intent_label.add_theme_color_override("font_color", FolkPalette.MALACHITE)
	else:
		enemy_intent_label.add_theme_color_override("font_color", FolkPalette.CINNABAR_DEEP)


func _refresh_player() -> void:
	if player_hp_label == null:
		return
	if state == null or state.player == null:
		player_hp_label.text = "气血 --"
		player_block_label.text = "护体 --"
		player_status_label.text = "状态 --"
		return
	var body: Combatant = state.player
	player_hp_label.text = "气血 %d/%d" % [body.hp, body.max_hp]
	player_block_label.text = "护体 %d" % body.block
	player_status_label.text = _status_text(body)


func _refresh_pips() -> void:
	var yang: int = 0
	var sha: int = 0
	if state != null:
		yang = state.yang_qi
		sha = state.sha_qi
	for i in yang_pips.size():
		var yang_fill: Color = FolkPalette.PAPER_DEEP
		if i < yang:
			yang_fill = FolkPalette.CINNABAR
		yang_pips[i].add_theme_stylebox_override("panel", _circle_style(yang_fill))
	for j in sha_pips.size():
		var mark: int = j + 1
		var sha_fill: Color = FolkPalette.PAPER_DEEP
		if mark <= sha:
			sha_fill = FolkPalette.INDIGO
		var border: Color = FolkPalette.INK
		if mark == 5 or mark == 8 or mark == 10:
			border = FolkPalette.GOLD
		sha_pips[j].add_theme_stylebox_override("panel", _flat_style(sha_fill, border, 3))


func _refresh_hand() -> void:
	if hand_box == null:
		return
	_free_children(hand_box)
	if state == null or state.deck == null:
		return
	var playable: bool = state.phase == CombatState.PHASE_PLAYER
	for i in state.deck.hand.size():
		var card: CardData = state.deck.hand[i]
		if card == null:
			continue
		var affordable: bool = playable and state.yang_qi >= card.yang_cost
		hand_box.add_child(_make_card(card, i, affordable))


func _refresh_result() -> void:
	if result_layer == null or result_label == null:
		return
	var ended: bool = state != null and state.phase == CombatState.PHASE_ENDED
	result_layer.visible = ended
	if ended:
		result_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	else:
		result_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not ended or state == null or state.player == null:
		return
	if state.player.hp > 0:
		result_label.text = "纸人散了\n你赢了"
	else:
		result_label.text = "阳气散尽\n你输了"


func _make_card(card: CardData, index: int, affordable: bool) -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(150.0, 196.0)
	panel.add_theme_stylebox_override("panel", _flat_style(FolkPalette.PAPER, FolkPalette.INK, 6))
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not affordable:
		panel.modulate = Color(1.0, 1.0, 1.0, 0.55)
	var box: VBoxContainer = VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	var stripe: ColorRect = ColorRect.new()
	stripe.custom_minimum_size = Vector2(0.0, 8.0)
	stripe.color = _faction_color(card.faction)
	stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(stripe)
	var top: HBoxContainer = HBoxContainer.new()
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(top)
	var cost: Label = Label.new()
	cost.text = "阳%d" % card.yang_cost
	cost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(cost)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(spacer)
	var sha: Label = Label.new()
	sha.text = CardText.sha_line(card)
	sha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(sha)
	var faction: Label = _small_label(CardText.faction_name(card.faction), 14)
	box.add_child(faction)
	var title: Label = _small_label(card.card_name, 20)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var body: Label = _small_label(CardText.describe_card(card), 15)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(124.0, 72.0)
	box.add_child(body)
	var hit: Button = Button.new()
	hit.flat = true
	hit.focus_mode = Control.FOCUS_NONE
	hit.disabled = not affordable
	hit.set_anchors_preset(Control.PRESET_FULL_RECT)
	hit.pressed.connect(_on_card_hit.bind(index))
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	hit.add_theme_stylebox_override("normal", empty)
	hit.add_theme_stylebox_override("hover", empty)
	hit.add_theme_stylebox_override("pressed", empty)
	hit.add_theme_stylebox_override("disabled", empty)
	hit.add_theme_stylebox_override("focus", empty)
	panel.add_child(hit)
	return panel


func _on_card_hit(index: int) -> void:
	play_hand_index(index)


func _build_ui() -> void:
	var stage: StageArt = StageArt.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(stage)
	# Fixed 1280×800 layout so the figures stay in the open middle of the stage.
	_place(self, _build_header(), 24.0, 16.0, 1256.0, 78.0)
	_place(self, _build_enemy_panel(), 24.0, 96.0, 336.0, 286.0)
	_place(self, _build_player_panel(), 944.0, 96.0, 1256.0, 430.0)
	_place(self, _build_log(), 24.0, 468.0, 1256.0, 548.0)
	_place(self, _build_hand_row(), 24.0, 560.0, 1256.0, 784.0)
	_build_result_layer()


func _place(parent: Control, node: Control, left: float, top: float, right: float, bottom: float) -> void:
	node.anchor_left = 0.0
	node.anchor_top = 0.0
	node.anchor_right = 0.0
	node.anchor_bottom = 0.0
	node.offset_left = left
	node.offset_top = top
	node.offset_right = right
	node.offset_bottom = bottom
	parent.add_child(node)


func _build_header() -> PanelContainer:
	var panel: PanelContainer = _paper_panel()
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	panel.add_child(row)
	var title: Label = _small_label("纸符志", 34)
	row.add_child(title)
	var note: Label = _small_label("试戏 · 占位界面", 16)
	note.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	note.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	row.add_child(note)
	turn_label = _small_label("第 1 回合", 22)
	row.add_child(turn_label)
	return panel


func _build_enemy_panel() -> PanelContainer:
	var panel: PanelContainer = _paper_panel()
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	enemy_name_label = _small_label("纸扎童子", 26)
	box.add_child(enemy_name_label)
	enemy_hp_label = _small_label("气血 --", 20)
	box.add_child(enemy_hp_label)
	enemy_block_label = _small_label("护体 --", 18)
	box.add_child(enemy_block_label)
	enemy_intent_label = _small_label("意图 --", 20)
	box.add_child(enemy_intent_label)
	enemy_status_label = _small_label("状态 --", 16)
	box.add_child(enemy_status_label)
	return panel


func _build_player_panel() -> PanelContainer:
	var panel: PanelContainer = _paper_panel()
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)
	box.add_child(_small_label("旅人", 26))
	player_hp_label = _small_label("气血 --", 20)
	box.add_child(player_hp_label)
	player_block_label = _small_label("护体 --", 18)
	box.add_child(player_block_label)
	yang_label = _small_label("阳气 0/3", 18)
	box.add_child(yang_label)
	box.add_child(_build_yang_pips())
	sha_label = _small_label("煞气 0/10", 18)
	box.add_child(sha_label)
	box.add_child(_build_sha_pips())
	player_status_label = _small_label("状态 --", 16)
	box.add_child(player_status_label)
	paper_label = _small_label("纸人 0", 16)
	box.add_child(paper_label)
	return panel


func _build_yang_pips() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var count: int = StarterEncounter.MAX_YANG
	for i in count:
		var pip: Panel = Panel.new()
		pip.custom_minimum_size = Vector2(22.0, 22.0)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.add_theme_stylebox_override("panel", _circle_style(FolkPalette.PAPER_DEEP))
		yang_pips.append(pip)
		row.add_child(pip)
	return row


func _build_sha_pips() -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	for i in CombatState.SHA_MAX:
		var pip: Panel = Panel.new()
		pip.custom_minimum_size = Vector2(22.0, 16.0)
		pip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pip.add_theme_stylebox_override("panel", _flat_style(FolkPalette.PAPER_DEEP, FolkPalette.INK, 2))
		sha_pips.append(pip)
		row.add_child(pip)
	return row


func _build_log() -> PanelContainer:
	var panel: PanelContainer = _paper_panel()
	log_label = _small_label("", 16)
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_label.custom_minimum_size = Vector2(0.0, 68.0)
	panel.add_child(log_label)
	return panel


func _build_hand_row() -> VBoxContainer:
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(row)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0.0, 214.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(scroll)
	hand_box = HBoxContainer.new()
	hand_box.add_theme_constant_override("separation", 10)
	hand_box.custom_minimum_size = Vector2(0.0, 200.0)
	scroll.add_child(hand_box)
	end_turn_button = Button.new()
	end_turn_button.text = "结束回合"
	end_turn_button.custom_minimum_size = Vector2(148.0, 72.0)
	end_turn_button.size_flags_vertical = Control.SIZE_SHRINK_END
	end_turn_button.pressed.connect(end_player_turn)
	row.add_child(end_turn_button)
	hint_label = _small_label("1-9 打出对应手牌    空格 结束回合    R 再战", 14)
	column.add_child(hint_label)
	return column


func _build_result_layer() -> void:
	result_layer = CenterContainer.new()
	result_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_layer.visible = false
	result_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(result_layer)
	var panel: PanelContainer = _paper_panel()
	panel.custom_minimum_size = Vector2(360.0, 220.0)
	result_layer.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	result_label = _small_label("", 32)
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(result_label)
	var again: Button = Button.new()
	again.text = "再战一场"
	again.custom_minimum_size = Vector2(180.0, 52.0)
	again.pressed.connect(restart_fight)
	box.add_child(again)


func _paper_panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_theme_stylebox_override("panel", _flat_style(FolkPalette.PAPER, FolkPalette.INK, 8))
	return panel


func _small_label(text: String, font_size: int) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", FolkPalette.INK)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _make_theme() -> Theme:
	var next: Theme = Theme.new()
	var font: Font = load(FONT_PATH) as Font
	if font == null:
		push_error("CombatScreen: missing font %s" % FONT_PATH)
	else:
		next.default_font = font
	next.default_font_size = 18
	next.set_color("font_color", "Label", FolkPalette.INK)
	next.set_color("font_color", "Button", FolkPalette.CREAM)
	next.set_color("font_hover_color", "Button", FolkPalette.CREAM)
	next.set_color("font_pressed_color", "Button", FolkPalette.PAPER)
	next.set_color("font_disabled_color", "Button", FolkPalette.INK)
	var normal: StyleBoxFlat = _flat_style(FolkPalette.CINNABAR, FolkPalette.INK, 8)
	var hover: StyleBoxFlat = _flat_style(FolkPalette.CINNABAR_DEEP, FolkPalette.INK, 8)
	var disabled: StyleBoxFlat = _flat_style(FolkPalette.PAPER_DEEP, FolkPalette.INK, 8)
	next.set_stylebox("normal", "Button", normal)
	next.set_stylebox("hover", "Button", hover)
	next.set_stylebox("pressed", "Button", hover)
	next.set_stylebox("disabled", "Button", disabled)
	next.set_stylebox("focus", "Button", normal)
	return next


func _flat_style(fill: Color, border: Color, radius: int) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(3)
	box.set_corner_radius_all(radius)
	box.set_content_margin_all(10)
	return box


func _circle_style(fill: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = _flat_style(fill, FolkPalette.INK, 11)
	box.set_content_margin_all(0)
	return box


func _faction_color(faction: String) -> Color:
	if faction == "wulei":
		return FolkPalette.CINNABAR
	if faction == "paper":
		return FolkPalette.GOLD
	if faction == "folk":
		return FolkPalette.MALACHITE
	return FolkPalette.INDIGO


func _intent_text(enemy: Combatant) -> String:
	var intent: String = EnemyAI.peek_intent(enemy)
	if intent == EnemyData.INTENT_ATTACK:
		return "意图  攻击 %d" % enemy.attack_damage
	if intent == EnemyData.INTENT_DEFEND:
		return "意图  防守 %d" % enemy.defend_block
	if intent.is_empty():
		return "意图  不明"
	return "意图  %s" % intent


func _status_text(body: Combatant) -> String:
	var parts: PackedStringArray = PackedStringArray()
	_append_status(parts, body, Combatant.STATUS_BURN)
	_append_status(parts, body, Combatant.STATUS_WEAK)
	_append_status(parts, body, Combatant.STATUS_VULNERABLE)
	_append_status(parts, body, Combatant.STATUS_FRAIL)
	if parts.is_empty():
		return "状态  无"
	return "状态  %s" % "  ".join(parts)


func _append_status(parts: PackedStringArray, body: Combatant, status_id: String) -> void:
	var stacks: int = body.get_status(status_id)
	if stacks <= 0:
		return
	parts.append("%s%d" % [CardText.status_name(status_id), stacks])


func _paper_text() -> String:
	if state == null:
		return "纸人 0"
	var extra: String = ""
	if not state.invoked_deities.is_empty():
		var last: String = state.invoked_deities[state.invoked_deities.size() - 1]
		extra = "  已请%s" % CardText.deity_name(last)
	return "纸人 %d%s" % [state.papers.size(), extra]


func _actor_name(actor_id: String) -> String:
	if state == null:
		return actor_id
	if state.player != null and actor_id == state.player.id:
		return state.player.display_name
	for i in state.enemies.size():
		var enemy: Combatant = state.enemies[i]
		if enemy.id == actor_id:
			return enemy.display_name
	return actor_id


func _card_name(card_id: String) -> String:
	var catalog: CardDB = _catalog()
	if catalog != null and catalog.has_card(card_id):
		var card: CardData = catalog.get_card(card_id)
		if card != null:
			return card.card_name
	return card_id


func _log(line: String) -> void:
	_log_lines.append(line)
	while _log_lines.size() > LOG_LIMIT:
		_log_lines.remove_at(0)


func _free_children(node: Node) -> void:
	var kids: Array[Node] = []
	for i in node.get_child_count():
		kids.append(node.get_child(i))
	for j in kids.size():
		node.remove_child(kids[j])
		kids[j].free()


func _mark_input_handled() -> void:
	var viewport: Viewport = get_viewport()
	if viewport != null:
		viewport.set_input_as_handled()
