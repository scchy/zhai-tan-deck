class_name TalismanCard
extends Control

## A paper playing card. Hover and focus lift it without covering the intent row.

signal chosen(index: int)

const CARD_SIZE: Vector2 = Vector2(176.0, 252.0)

var hand_index: int = 0
var affordable: bool = true

var _rest: Vector2 = Vector2.ZERO
var _rest_rotation: float = 0.0
var _hot: bool = false
var _card: CardData = null
var _cost_label: Label
var _sha_label: Label
var _faction_label: Label
var _name_label: Label
var _body_label: Label


func _ready() -> void:
	custom_minimum_size = CARD_SIZE
	size = CARD_SIZE
	pivot_offset = Vector2(CARD_SIZE.x * 0.5, CARD_SIZE.y)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	focus_mode = Control.FOCUS_ALL
	mouse_entered.connect(_set_hot.bind(true))
	mouse_exited.connect(_set_hot.bind(false))
	focus_entered.connect(_set_hot.bind(true))
	focus_exited.connect(_set_hot.bind(false))
	_build_labels()


func present(card: CardData, index: int, can_pay: bool) -> void:
	_card = card
	hand_index = index
	affordable = can_pay
	if _cost_label == null:
		_build_labels()
	_cost_label.text = str(card.yang_cost)
	var cost_color: Color = FolkPalette.CREAM if can_pay else FolkPalette.INK
	_cost_label.add_theme_color_override("font_color", cost_color)
	_sha_label.text = CardText.sha_line(card)
	_sha_label.add_theme_color_override("font_color", FolkPalette.CINNABAR_DEEP)
	_faction_label.text = CardText.faction_name(card.faction)
	_name_label.text = card.card_name
	_body_label.text = CardText.describe_card(card)
	modulate = Color(1.0, 1.0, 1.0, 1.0) if can_pay else Color(1.0, 1.0, 1.0, 0.45)
	queue_redraw()


func place(rest: Vector2, rest_rotation: float) -> void:
	_rest = rest
	_rest_rotation = rest_rotation
	_apply_pose()


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if not mouse_event.pressed or mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return
	if not affordable:
		return
	chosen.emit(hand_index)
	accept_event()


func _set_hot(hot: bool) -> void:
	_hot = hot
	_apply_pose()


func _apply_pose() -> void:
	if _hot and affordable:
		position = _rest + Vector2(0.0, -120.0)
		rotation = 0.0
		scale = Vector2(1.28, 1.28)
		z_index = 40
	else:
		position = _rest
		rotation = _rest_rotation
		scale = Vector2.ONE
		z_index = 0


func _build_labels() -> void:
	if _cost_label != null:
		return
	_cost_label = _label(20, HORIZONTAL_ALIGNMENT_CENTER)
	_cost_label.position = Vector2(10.0, 12.0)
	_cost_label.size = Vector2(36.0, 32.0)
	add_child(_cost_label)
	_sha_label = _label(15, HORIZONTAL_ALIGNMENT_RIGHT)
	_sha_label.position = Vector2(86.0, 16.0)
	_sha_label.size = Vector2(78.0, 24.0)
	add_child(_sha_label)
	_faction_label = _label(13, HORIZONTAL_ALIGNMENT_LEFT)
	_faction_label.position = Vector2(14.0, 52.0)
	_faction_label.size = Vector2(148.0, 20.0)
	add_child(_faction_label)
	_name_label = _label(22, HORIZONTAL_ALIGNMENT_CENTER)
	_name_label.position = Vector2(12.0, 78.0)
	_name_label.size = Vector2(152.0, 64.0)
	_name_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	add_child(_name_label)
	_body_label = _label(16, HORIZONTAL_ALIGNMENT_LEFT)
	_body_label.position = Vector2(14.0, 148.0)
	_body_label.size = Vector2(148.0, 78.0)
	_body_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	add_child(_body_label)


func _label(font_size: int, align: HorizontalAlignment) -> Label:
	var label: Label = Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", FolkPalette.INK)
	label.horizontal_alignment = align
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _draw() -> void:
	var rect: Rect2 = Rect2(Vector2.ZERO, CARD_SIZE)
	draw_rect(rect, FolkPalette.PAPER)
	draw_rect(rect, FolkPalette.CINNABAR, false, 2.0)
	draw_rect(rect.grow(-6.0), FolkPalette.GOLD, false, 1.5)
	draw_circle(Vector2(28.0, 28.0), 16.0, FolkPalette.CINNABAR if affordable else FolkPalette.PAPER_DEEP)
	draw_arc(Vector2(28.0, 28.0), 16.0, 0.0, TAU, 20, FolkPalette.GOLD, 1.5, true)
	var stripe: Color = _faction_color()
	draw_rect(Rect2(8.0, CARD_SIZE.y - 16.0, CARD_SIZE.x - 16.0, 8.0), stripe)
	if affordable:
		draw_rect(Rect2(4.0, 4.0, 10.0, 2.0), FolkPalette.GOLD)
		draw_rect(Rect2(4.0, 4.0, 2.0, 10.0), FolkPalette.GOLD)
		draw_rect(Rect2(CARD_SIZE.x - 14.0, 4.0, 10.0, 2.0), FolkPalette.GOLD)
		draw_rect(Rect2(CARD_SIZE.x - 6.0, 4.0, 2.0, 10.0), FolkPalette.GOLD)


func _faction_color() -> Color:
	if _card == null:
		return FolkPalette.GOLD
	if _card.faction == "wulei":
		return FolkPalette.CINNABAR
	if _card.faction == "paper":
		return FolkPalette.GOLD_DEEP
	if _card.faction == "folk":
		return FolkPalette.PINE
	return FolkPalette.MINERAL
