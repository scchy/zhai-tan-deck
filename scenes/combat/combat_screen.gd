class_name CombatScreen
extends Control

## Playable fight HUD. Input goes down into CombatState; signals come back up.
## Layout: slim header, open courtyard, bottom hand. See docs/combat-ui.md.

const LOG_LIMIT: int = 3
const FONT_PATH: String = "res://assets/fonts/ZhaiTanText-Regular.ttf"
const HAND_WIDTH: float = 1120.0

var state: CombatState = null
var turn_label: Label
var enemy_name_label: Label
var enemy_hp_label: Label
var enemy_block_label: Label
var enemy_status_label: Label
var intent_label: Label
var player_name_label: Label
var player_hp_label: Label
var player_block_label: Label
var player_status_label: Label
var yang_label: Label
var sha_label: Label
var paper_label: Label
var draw_pile_label: Label
var discard_pile_label: Label
var log_label: Label
var result_label: Label
var result_layer: CenterContainer
var end_turn_button: Button
var hand_box: Control
var player_hp_bar: HpBar
var enemy_hp_bar: HpBar
var sha_meter: ShaMeter
var yang_beads: YangBeads
var intent_mark: IntentMark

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
	var actor_name: String = _actor_name(target_id)
	if hp_loss <= 0:
		_log("%s 的护体挡下了攻势" % actor_name)
	else:
		_log("%s 受到 %d 点伤害" % [actor_name, hp_loss])


func _on_block_gained(target_id: String, amount: int) -> void:
	_log("%s 获得 %d 点护体" % [_actor_name(target_id), amount])


func _on_status_applied(target_id: String, status_id: String, stacks: int, _total: int) -> void:
	_log("%s 附上%s %d" % [_actor_name(target_id), CardText.status_name(status_id), stacks])


func _on_burn_ticked(target_id: String, amount: int) -> void:
	_log("%s 被灼烧灼去 %d 点" % [_actor_name(target_id), amount])


func _on_sha_threshold(threshold: int, current: int) -> void:
	_log("煞气触及 %d（当前 %d）" % [threshold, current])


func _on_enemy_acted(enemy_id: String, intent: String) -> void:
	var actor_name: String = _actor_name(enemy_id)
	if intent == EnemyData.INTENT_ATTACK:
		_log("%s 发起攻击" % actor_name)
	elif intent == EnemyData.INTENT_DEFEND:
		_log("%s 架起护体" % actor_name)
	else:
		_log("%s 行动 %s" % [actor_name, intent])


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
	_refresh_banner()
	_refresh_fighters()
	_refresh_resources()
	_refresh_hand()
	_refresh_result()
	if log_label != null:
		log_label.text = "\n".join(_log_lines)


func _refresh_banner() -> void:
	var turn_number: int = 1
	if state != null:
		turn_number = state.turn_number
	if turn_label != null:
		turn_label.text = "第 %d 回合" % turn_number


func _refresh_fighters() -> void:
	_refresh_player()
	_refresh_enemy()


func _refresh_player() -> void:
	if player_hp_label == null:
		return
	if state == null or state.player == null:
		player_hp_label.text = "--"
		player_block_label.text = "护体 --"
		player_status_label.text = ""
		if player_hp_bar != null:
			player_hp_bar.set_ratio(0.0)
		return
	var body: Combatant = state.player
	player_name_label.text = body.display_name
	player_hp_label.text = "%d/%d" % [body.hp, body.max_hp]
	player_block_label.text = "护体 %d" % body.block
	player_status_label.text = _status_text(body)
	if paper_label != null:
		paper_label.text = _paper_text()
	if player_hp_bar != null and body.max_hp > 0:
		player_hp_bar.set_ratio(float(body.hp) / float(body.max_hp))


func _refresh_enemy() -> void:
	if enemy_name_label == null:
		return
	if state == null or state.enemies.is_empty():
		enemy_name_label.text = "无人登台"
		enemy_hp_label.text = "--"
		enemy_block_label.text = "护体 --"
		enemy_status_label.text = ""
		intent_label.text = "--"
		return
	var index: int = state.selected_enemy_index
	if index < 0 or index >= state.enemies.size():
		index = 0
	var enemy: Combatant = state.enemies[index]
	enemy_name_label.text = enemy.display_name
	enemy_hp_label.text = "%d/%d" % [enemy.hp, enemy.max_hp]
	enemy_block_label.text = "护体 %d" % enemy.block
	enemy_status_label.text = _status_text(enemy)
	if enemy_hp_bar != null and enemy.max_hp > 0:
		enemy_hp_bar.set_ratio(float(enemy.hp) / float(enemy.max_hp))
	var intent: String = EnemyAI.peek_intent(enemy)
	if intent_mark != null:
		intent_mark.set_intent(intent)
	if intent == EnemyData.INTENT_ATTACK:
		intent_label.text = str(enemy.attack_damage)
		intent_label.add_theme_color_override("font_color", FolkPalette.CINNABAR_DEEP)
	elif intent == EnemyData.INTENT_DEFEND:
		intent_label.text = str(enemy.defend_block)
		intent_label.add_theme_color_override("font_color", FolkPalette.PINE_DEEP)
	elif intent.is_empty():
		intent_label.text = "--"
	else:
		intent_label.text = intent


func _refresh_resources() -> void:
	var yang: int = 0
	var yang_max: int = StarterEncounter.MAX_YANG
	var sha: int = 0
	var draw_count: int = 0
	var discard_count: int = 0
	if state != null:
		yang = state.yang_qi
		yang_max = state.max_yang_qi
		sha = state.sha_qi
		if state.deck != null:
			draw_count = state.deck.draw_pile.size()
			discard_count = state.deck.discard_pile.size()
	if yang_label != null:
		yang_label.text = "阳气 %d/%d" % [yang, yang_max]
	if sha_label != null:
		sha_label.text = "煞气 %d/%d" % [sha, CombatState.SHA_MAX]
	if yang_beads != null:
		yang_beads.set_counts(yang, yang_max)
	if sha_meter != null:
		sha_meter.set_filled(sha)
	if draw_pile_label != null:
		draw_pile_label.text = "牌库 %d" % draw_count
	if discard_pile_label != null:
		discard_pile_label.text = "弃牌 %d" % discard_count
	if end_turn_button != null:
		var can_end: bool = state != null and state.phase == CombatState.PHASE_PLAYER
		end_turn_button.disabled = not can_end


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
		var view: TalismanCard = TalismanCard.new()
		hand_box.add_child(view)
		var can_pay: bool = playable and state.yang_qi >= card.yang_cost
		view.present(card, i, can_pay)
		view.chosen.connect(_on_card_hit)
	_fan_cards()


func _fan_cards() -> void:
	var count: int = hand_box.get_child_count()
	if count == 0:
		return
	var card_w: float = TalismanCard.CARD_SIZE.x
	var gap: float = 0.0
	if count > 1:
		gap = minf(124.0, (HAND_WIDTH - card_w) / float(count - 1))
	var span: float = gap * float(count - 1)
	var left: float = (HAND_WIDTH - card_w - span) * 0.5
	var mid: float = float(count - 1) * 0.5
	for i in count:
		var view: TalismanCard = hand_box.get_child(i) as TalismanCard
		if view == null:
			continue
		var x: float = left + gap * float(i)
		var y: float = 24.0 + abs(float(i) - mid) * 14.0
		var rot: float = (float(i) - mid) * 0.07
		view.place(Vector2(x, y), rot)


func _on_card_hit(index: int) -> void:
	play_hand_index(index)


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


func _build_ui() -> void:
	var stage: StageArt = StageArt.new()
	stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)

	var player_art: FighterArt = FighterArt.new()
	player_art.kind = FighterArt.KIND_PLAYER
	_place(player_art, 90.0, 150.0, 430.0, 680.0)
	var doll_art: FighterArt = FighterArt.new()
	doll_art.kind = FighterArt.KIND_DOLL
	_place(doll_art, 1500.0, 130.0, 1860.0, 690.0)

	sha_meter = ShaMeter.new()
	_place(sha_meter, 448.0, 210.0, 496.0, 620.0)
	sha_label = _label("煞气 0/10", 16, FolkPalette.INK, HORIZONTAL_ALIGNMENT_LEFT)
	_place(sha_label, 430.0, 628.0, 560.0, 656.0)

	_build_player_plate()
	_build_enemy_plate()
	_build_intent()

	var ticker: Ticker = Ticker.new()
	ticker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(ticker, 24.0, 68.0, 430.0, 142.0)
	log_label = _label("", 16, FolkPalette.INK, HORIZONTAL_ALIGNMENT_LEFT)
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	log_label.position = Vector2(10.0, 6.0)
	log_label.size = Vector2(390.0, 64.0)
	ticker.add_child(log_label)

	var header: HeaderBar = HeaderBar.new()
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(header, 0.0, 0.0, 1920.0, 58.0)
	var title: Label = _label("纸符志", 32, FolkPalette.CREAM, HORIZONTAL_ALIGNMENT_LEFT)
	title.position = Vector2(28.0, 8.0)
	title.size = Vector2(280.0, 42.0)
	header.add_child(title)
	turn_label = _label("第 1 回合", 22, FolkPalette.GOLD, HORIZONTAL_ALIGNMENT_RIGHT)
	turn_label.position = Vector2(1560.0, 14.0)
	turn_label.size = Vector2(320.0, 32.0)
	header.add_child(turn_label)

	hand_box = Control.new()
	hand_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hand_box.clip_contents = false
	hand_box.z_index = 5
	_place(hand_box, 400.0, 760.0, 400.0 + HAND_WIDTH, 1070.0)

	_build_bottom_chrome()
	_build_result_layer()


func _build_player_plate() -> void:
	player_name_label = _label("旅人", 26, FolkPalette.INK, HORIZONTAL_ALIGNMENT_LEFT)
	_place(player_name_label, 100.0, 688.0, 280.0, 722.0)
	player_hp_bar = HpBar.new()
	player_hp_bar.fill_color = FolkPalette.MINERAL
	_place(player_hp_bar, 100.0, 726.0, 300.0, 748.0)
	player_hp_label = _label("--", 18, FolkPalette.INK, HORIZONTAL_ALIGNMENT_LEFT)
	_place(player_hp_label, 308.0, 722.0, 420.0, 750.0)
	player_block_label = _label("护体 0", 20, FolkPalette.PINE_DEEP, HORIZONTAL_ALIGNMENT_LEFT)
	_place(player_block_label, 100.0, 752.0, 240.0, 782.0)
	player_status_label = _label("", 15, FolkPalette.INK, HORIZONTAL_ALIGNMENT_LEFT)
	_place(player_status_label, 100.0, 782.0, 430.0, 808.0)
	paper_label = _label("纸人 0", 15, FolkPalette.LACQUER, HORIZONTAL_ALIGNMENT_LEFT)
	_place(paper_label, 248.0, 752.0, 430.0, 782.0)


func _build_enemy_plate() -> void:
	enemy_name_label = _label("纸扎童子", 26, FolkPalette.INK, HORIZONTAL_ALIGNMENT_RIGHT)
	_place(enemy_name_label, 1500.0, 696.0, 1840.0, 730.0)
	enemy_hp_bar = HpBar.new()
	enemy_hp_bar.fill_color = FolkPalette.CINNABAR
	_place(enemy_hp_bar, 1580.0, 734.0, 1780.0, 756.0)
	enemy_hp_label = _label("--", 18, FolkPalette.INK, HORIZONTAL_ALIGNMENT_RIGHT)
	_place(enemy_hp_label, 1380.0, 730.0, 1570.0, 758.0)
	enemy_block_label = _label("护体 0", 20, FolkPalette.PINE_DEEP, HORIZONTAL_ALIGNMENT_RIGHT)
	_place(enemy_block_label, 1580.0, 760.0, 1840.0, 790.0)
	enemy_status_label = _label("", 15, FolkPalette.INK, HORIZONTAL_ALIGNMENT_RIGHT)
	_place(enemy_status_label, 1500.0, 792.0, 1840.0, 818.0)


func _build_intent() -> void:
	intent_mark = IntentMark.new()
	intent_mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(intent_mark, 1596.0, 64.0, 1672.0, 148.0)
	intent_label = _label("0", 48, FolkPalette.CINNABAR_DEEP, HORIZONTAL_ALIGNMENT_CENTER)
	_place(intent_label, 1676.0, 68.0, 1788.0, 144.0)


func _build_bottom_chrome() -> void:
	yang_beads = YangBeads.new()
	yang_beads.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(yang_beads, 36.0, 900.0, 180.0, 964.0)
	yang_label = _label("阳气 0/3", 18, FolkPalette.INK, HORIZONTAL_ALIGNMENT_LEFT)
	_place(yang_label, 36.0, 968.0, 200.0, 998.0)
	draw_pile_label = _label("牌库 0", 18, FolkPalette.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_place(draw_pile_label, 200.0, 930.0, 330.0, 990.0)
	discard_pile_label = _label("弃牌 0", 18, FolkPalette.INK, HORIZONTAL_ALIGNMENT_CENTER)
	_place(discard_pile_label, 1520.0, 900.0, 1660.0, 960.0)
	end_turn_button = Button.new()
	end_turn_button.text = "结束回合"
	end_turn_button.focus_mode = Control.FOCUS_NONE
	end_turn_button.add_theme_font_size_override("font_size", 26)
	var normal: StyleBoxFlat = _lacquer_button(FolkPalette.CINNABAR)
	var hover: StyleBoxFlat = _lacquer_button(FolkPalette.CINNABAR_DEEP)
	var disabled: StyleBoxFlat = _lacquer_button(FolkPalette.PAPER_DEEP)
	end_turn_button.add_theme_stylebox_override("normal", normal)
	end_turn_button.add_theme_stylebox_override("hover", hover)
	end_turn_button.add_theme_stylebox_override("pressed", hover)
	end_turn_button.add_theme_stylebox_override("disabled", disabled)
	end_turn_button.add_theme_stylebox_override("focus", normal)
	end_turn_button.z_index = 6
	_place(end_turn_button, 1672.0, 960.0, 1896.0, 1052.0)
	end_turn_button.pressed.connect(end_player_turn)


func _build_result_layer() -> void:
	result_layer = CenterContainer.new()
	result_layer.set_anchors_preset(Control.PRESET_FULL_RECT)
	result_layer.visible = false
	result_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_layer.z_index = 80
	add_child(result_layer)
	var dim: ColorRect = ColorRect.new()
	dim.color = Color(0.12, 0.18, 0.28, 0.45)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	result_layer.add_child(dim)
	var panel: PanelContainer = PanelContainer.new()
	panel.custom_minimum_size = Vector2(420.0, 240.0)
	panel.add_theme_stylebox_override("panel", _paper_card_style())
	result_layer.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	result_label = _label("", 36, FolkPalette.INK, HORIZONTAL_ALIGNMENT_CENTER)
	box.add_child(result_label)
	var again: Button = Button.new()
	again.text = "再战一场"
	again.custom_minimum_size = Vector2(200.0, 56.0)
	again.focus_mode = Control.FOCUS_NONE
	var again_style: StyleBoxFlat = _lacquer_button(FolkPalette.CINNABAR)
	again.add_theme_stylebox_override("normal", again_style)
	again.add_theme_stylebox_override("hover", _lacquer_button(FolkPalette.CINNABAR_DEEP))
	again.add_theme_stylebox_override("pressed", _lacquer_button(FolkPalette.CINNABAR_DEEP))
	again.add_theme_stylebox_override("focus", again_style)
	again.pressed.connect(restart_fight)
	box.add_child(again)


func _place(node: Control, left: float, top: float, right: float, bottom: float) -> void:
	node.anchor_left = 0.0
	node.anchor_top = 0.0
	node.anchor_right = 0.0
	node.anchor_bottom = 0.0
	node.offset_left = left
	node.offset_top = top
	node.offset_right = right
	node.offset_bottom = bottom
	node.mouse_filter = node.mouse_filter
	add_child(node)


func _label(text: String, font_size: int, color: Color, align: HorizontalAlignment) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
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
	return next


func _lacquer_button(fill: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = FolkPalette.GOLD
	box.set_border_width_all(2)
	box.set_corner_radius_all(2)
	box.set_content_margin_all(8)
	return box


func _paper_card_style() -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = FolkPalette.PAPER
	box.border_color = FolkPalette.CINNABAR
	box.set_border_width_all(3)
	box.set_corner_radius_all(2)
	box.set_content_margin_all(24)
	return box


func _status_text(body: Combatant) -> String:
	var parts: PackedStringArray = PackedStringArray()
	_append_status(parts, body, Combatant.STATUS_BURN)
	_append_status(parts, body, Combatant.STATUS_WEAK)
	_append_status(parts, body, Combatant.STATUS_VULNERABLE)
	_append_status(parts, body, Combatant.STATUS_FRAIL)
	if parts.is_empty():
		return ""
	return " ".join(parts)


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


class HeaderBar extends Control:
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), FolkPalette.LACQUER)
		draw_rect(Rect2(0.0, size.y - 4.0, size.x, 4.0), FolkPalette.GOLD)


class Ticker extends Control:
	func _draw() -> void:
		var rect: Rect2 = Rect2(Vector2.ZERO, size)
		draw_rect(rect, Color(1.0, 0.96, 0.90, 0.92))
		draw_rect(rect, FolkPalette.GOLD, false, 1.5)


class HpBar extends Control:
	var ratio: float = 1.0
	var fill_color: Color = FolkPalette.CINNABAR

	func set_ratio(next: float) -> void:
		ratio = clampf(next, 0.0, 1.0)
		queue_redraw()

	func _draw() -> void:
		var rect: Rect2 = Rect2(Vector2.ZERO, size)
		draw_rect(rect, FolkPalette.PAPER_DEEP)
		draw_rect(Rect2(0.0, 0.0, size.x * ratio, size.y), fill_color)
		draw_rect(rect, FolkPalette.GOLD_DEEP, false, 2.0)


class ShaMeter extends Control:
	var filled: int = 0

	func set_filled(next: int) -> void:
		filled = next
		queue_redraw()

	func _draw() -> void:
		var cells: int = CombatState.SHA_MAX
		if cells <= 0 or size.y < 10.0:
			return
		draw_rect(Rect2(Vector2.ZERO, size), FolkPalette.LACQUER)
		var inset: float = 4.0
		var gap: float = 3.0
		var inner_h: float = size.y - inset * 2.0
		var cell_h: float = (inner_h - gap * float(cells - 1)) / float(cells)
		for i in cells:
			var mark: int = cells - i
			var y: float = inset + float(i) * (cell_h + gap)
			var on: bool = mark <= filled
			var fill: Color = FolkPalette.MINERAL if on else FolkPalette.PAPER
			var border: Color = FolkPalette.GOLD if (mark == 5 or mark == 8 or mark == 10) else FolkPalette.GOLD_DEEP
			var rect: Rect2 = Rect2(inset, y, size.x - inset * 2.0, cell_h)
			draw_rect(rect, fill)
			draw_rect(rect, border, false, 1.5)


class YangBeads extends Control:
	var current: int = 0
	var maximum: int = 3

	func set_counts(now: int, cap: int) -> void:
		current = now
		maximum = cap
		queue_redraw()

	func _draw() -> void:
		if maximum <= 0:
			return
		var gap: float = 8.0
		var bead: float = minf(36.0, (size.x - gap * float(maximum - 1)) / float(maximum))
		for i in maximum:
			var x: float = float(i) * (bead + gap) + bead * 0.5
			var center: Vector2 = Vector2(x, size.y * 0.5)
			var fill: Color = FolkPalette.CINNABAR if i < current else FolkPalette.PAPER
			draw_circle(center, bead * 0.5, fill)
			draw_arc(center, bead * 0.5, 0.0, TAU, 20, FolkPalette.GOLD_DEEP, 2.0, true)


class IntentMark extends Control:
	var intent: String = ""

	func set_intent(next: String) -> void:
		intent = next
		queue_redraw()

	func _draw() -> void:
		var center: Vector2 = size * 0.5
		if intent == EnemyData.INTENT_DEFEND:
			var shield: PackedVector2Array = PackedVector2Array([
				center + Vector2(0.0, -size.y * 0.42),
				center + Vector2(size.x * 0.42, -size.y * 0.16),
				center + Vector2(size.x * 0.34, size.y * 0.28),
				center + Vector2(0.0, size.y * 0.46),
				center + Vector2(-size.x * 0.34, size.y * 0.28),
				center + Vector2(-size.x * 0.42, -size.y * 0.16),
			])
			draw_colored_polygon(shield, FolkPalette.PINE)
			var closed: PackedVector2Array = shield.duplicate()
			closed.append(shield[0])
			draw_polyline(closed, FolkPalette.GOLD, 2.0, true)
		else:
			var blade: PackedVector2Array = PackedVector2Array([
				center + Vector2(0.0, -size.y * 0.46),
				center + Vector2(size.x * 0.28, -size.y * 0.05),
				center + Vector2(0.0, size.y * 0.46),
				center + Vector2(-size.x * 0.28, -size.y * 0.05),
			])
			draw_colored_polygon(blade, FolkPalette.CINNABAR)
			var blade_closed: PackedVector2Array = blade.duplicate()
			blade_closed.append(blade[0])
			draw_polyline(blade_closed, FolkPalette.GOLD, 2.0, true)
