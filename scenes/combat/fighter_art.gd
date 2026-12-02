class_name FighterArt
extends Control

## Decorative nianhua figures. Adult proportions, flat gouache, no lettering.

const KIND_PLAYER: String = "player"
const KIND_DOLL: String = "doll"

var kind: String = KIND_PLAYER


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var box: Vector2 = size
	if box.x < 40.0 or box.y < 40.0:
		return
	if kind == KIND_DOLL:
		_doll(box)
	else:
		_traveler(box)


func _at(box: Vector2, x: float, y: float) -> Vector2:
	return Vector2(x / 320.0 * box.x, y / 520.0 * box.y)


func _traveler(box: Vector2) -> void:
	_ground_shadow(box, 160.0, 492.0, 78.0, 12.0)
	_shoes(box, 132.0, 188.0)
	var robe: PackedVector2Array = PackedVector2Array([
		_at(box, 108.0, 176.0),
		_at(box, 214.0, 176.0),
		_at(box, 246.0, 468.0),
		_at(box, 74.0, 468.0),
	])
	_poly(robe, FolkPalette.ROBE, FolkPalette.LINE, 2.0)
	var shade: PackedVector2Array = PackedVector2Array([
		_at(box, 168.0, 188.0),
		_at(box, 214.0, 180.0),
		_at(box, 236.0, 460.0),
		_at(box, 176.0, 468.0),
	])
	_poly(shade, FolkPalette.ROBE_SHADOW, FolkPalette.ROBE_SHADOW, 1.0)
	var sleeve_l: PackedVector2Array = PackedVector2Array([
		_at(box, 112.0, 188.0),
		_at(box, 78.0, 210.0),
		_at(box, 62.0, 300.0),
		_at(box, 108.0, 292.0),
	])
	_poly(sleeve_l, FolkPalette.ROBE, FolkPalette.LINE, 2.0)
	_ellipse_design(box, 64.0, 308.0, 12.0, 10.0, FolkPalette.SKIN, FolkPalette.LINE)
	var sleeve_r: PackedVector2Array = PackedVector2Array([
		_at(box, 210.0, 188.0),
		_at(box, 250.0, 206.0),
		_at(box, 262.0, 292.0),
		_at(box, 214.0, 286.0),
	])
	_poly(sleeve_r, FolkPalette.MINERAL, FolkPalette.LINE, 2.0)
	_ellipse_design(box, 258.0, 300.0, 12.0, 10.0, FolkPalette.SKIN, FolkPalette.LINE)
	_rect_design(box, 118.0, 248.0, 84.0, 14.0, FolkPalette.GOLD, FolkPalette.GOLD_DEEP)
	var collar: PackedVector2Array = PackedVector2Array([
		_at(box, 160.0, 168.0),
		_at(box, 128.0, 214.0),
		_at(box, 160.0, 196.0),
		_at(box, 192.0, 214.0),
	])
	_poly(collar, FolkPalette.CREAM, FolkPalette.LINE, 1.5)
	_rect_design(box, 92.0, 300.0, 36.0, 48.0, FolkPalette.PAPER, FolkPalette.CINNABAR)
	_ellipse_design(box, 160.0, 148.0, 16.0, 18.0, FolkPalette.SKIN, FolkPalette.LINE)
	_ellipse_design(box, 160.0, 96.0, 40.0, 46.0, FolkPalette.SKIN, FolkPalette.LINE)
	_ellipse_design(box, 160.0, 78.0, 42.0, 30.0, FolkPalette.HAIR, FolkPalette.HAIR)
	_rect_design(box, 124.0, 70.0, 72.0, 16.0, FolkPalette.HAIR, FolkPalette.HAIR)
	_face(box, 160.0, 100.0)


func _doll(box: Vector2) -> void:
	_ground_shadow(box, 160.0, 496.0, 90.0, 12.0)
	_shoes(box, 126.0, 196.0)
	var robe: PackedVector2Array = PackedVector2Array([
		_at(box, 78.0, 196.0),
		_at(box, 242.0, 196.0),
		_at(box, 286.0, 478.0),
		_at(box, 34.0, 478.0),
	])
	_poly(robe, FolkPalette.CINNABAR, FolkPalette.LACQUER, 2.0)
	var shade: PackedVector2Array = PackedVector2Array([
		_at(box, 176.0, 210.0),
		_at(box, 242.0, 200.0),
		_at(box, 270.0, 470.0),
		_at(box, 186.0, 478.0),
	])
	_poly(shade, FolkPalette.CINNABAR_DEEP, FolkPalette.CINNABAR_DEEP, 1.0)
	var sleeve_l: PackedVector2Array = PackedVector2Array([
		_at(box, 86.0, 206.0),
		_at(box, 36.0, 230.0),
		_at(box, 28.0, 340.0),
		_at(box, 92.0, 328.0),
	])
	_poly(sleeve_l, FolkPalette.CINNABAR, FolkPalette.LACQUER, 2.0)
	_ellipse_design(box, 32.0, 348.0, 12.0, 10.0, FolkPalette.WHITE_FACE, FolkPalette.LACQUER)
	var sleeve_r: PackedVector2Array = PackedVector2Array([
		_at(box, 234.0, 206.0),
		_at(box, 286.0, 228.0),
		_at(box, 292.0, 338.0),
		_at(box, 228.0, 326.0),
	])
	_poly(sleeve_r, FolkPalette.CINNABAR_DEEP, FolkPalette.LACQUER, 2.0)
	_ellipse_design(box, 288.0, 346.0, 12.0, 10.0, FolkPalette.WHITE_FACE, FolkPalette.LACQUER)
	_rect_design(box, 70.0, 300.0, 180.0, 12.0, FolkPalette.GOLD, FolkPalette.GOLD_DEEP)
	_rect_design(box, 48.0, 448.0, 224.0, 14.0, FolkPalette.GOLD, FolkPalette.GOLD_DEEP)
	_rect_design(box, 136.0, 230.0, 48.0, 64.0, FolkPalette.PAPER, FolkPalette.GOLD_DEEP)
	_ellipse_design(box, 160.0, 168.0, 18.0, 16.0, FolkPalette.WHITE_FACE, FolkPalette.LINE)
	_ellipse_design(box, 160.0, 112.0, 38.0, 50.0, FolkPalette.WHITE_FACE, FolkPalette.LINE)
	var crown: PackedVector2Array = PackedVector2Array([
		_at(box, 96.0, 86.0),
		_at(box, 224.0, 86.0),
		_at(box, 208.0, 18.0),
		_at(box, 112.0, 18.0),
	])
	_poly(crown, FolkPalette.GOLD, FolkPalette.LACQUER, 2.0)
	_rect_design(box, 70.0, 78.0, 28.0, 36.0, FolkPalette.CINNABAR, FolkPalette.LACQUER)
	_rect_design(box, 222.0, 78.0, 28.0, 36.0, FolkPalette.CINNABAR, FolkPalette.LACQUER)
	_rect_design(box, 142.0, 8.0, 36.0, 22.0, FolkPalette.CINNABAR, FolkPalette.LACQUER)
	_opera_face(box, 160.0, 112.0)


func _ground_shadow(box: Vector2, cx: float, cy: float, rx: float, ry: float) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	var steps: int = 16
	for i in steps:
		var angle: float = TAU * float(i) / float(steps)
		pts.append(_at(box, cx + cos(angle) * rx, cy + sin(angle) * ry))
	draw_colored_polygon(pts, FolkPalette.STONE_DARK)


func _shoes(box: Vector2, left_x: float, right_x: float) -> void:
	_ellipse_design(box, left_x, 486.0, 22.0, 10.0, FolkPalette.HAIR, FolkPalette.HAIR)
	_ellipse_design(box, right_x, 486.0, 22.0, 10.0, FolkPalette.HAIR, FolkPalette.HAIR)


func _face(box: Vector2, cx: float, cy: float) -> void:
	draw_line(_at(box, cx - 16.0, cy - 8.0), _at(box, cx - 6.0, cy - 8.0), FolkPalette.INK, 2.0, true)
	draw_line(_at(box, cx + 6.0, cy - 8.0), _at(box, cx + 16.0, cy - 8.0), FolkPalette.INK, 2.0, true)
	draw_line(_at(box, cx, cy + 2.0), _at(box, cx, cy + 12.0), FolkPalette.SKIN_SHADOW, 2.0, true)
	draw_line(_at(box, cx - 8.0, cy + 20.0), _at(box, cx + 8.0, cy + 20.0), FolkPalette.CINNABAR_DEEP, 2.0, true)


func _opera_face(box: Vector2, cx: float, cy: float) -> void:
	draw_line(_at(box, cx - 22.0, cy - 10.0), _at(box, cx - 8.0, cy - 16.0), FolkPalette.CINNABAR, 3.0, true)
	draw_line(_at(box, cx + 8.0, cy - 16.0), _at(box, cx + 22.0, cy - 10.0), FolkPalette.CINNABAR, 3.0, true)
	draw_line(_at(box, cx - 14.0, cy - 2.0), _at(box, cx - 4.0, cy - 2.0), FolkPalette.INK, 2.0, true)
	draw_line(_at(box, cx + 4.0, cy - 2.0), _at(box, cx + 14.0, cy - 2.0), FolkPalette.INK, 2.0, true)
	draw_line(_at(box, cx - 6.0, cy + 18.0), _at(box, cx + 6.0, cy + 18.0), FolkPalette.CINNABAR_DEEP, 2.0, true)


func _rect_design(box: Vector2, x: float, y: float, w: float, h: float, fill: Color, outline: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		_at(box, x, y),
		_at(box, x + w, y),
		_at(box, x + w, y + h),
		_at(box, x, y + h),
	])
	_poly(pts, fill, outline, 1.5)


func _ellipse_design(box: Vector2, cx: float, cy: float, rx: float, ry: float, fill: Color, outline: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array()
	var steps: int = 22
	for i in steps:
		var angle: float = TAU * float(i) / float(steps)
		pts.append(_at(box, cx + cos(angle) * rx, cy + sin(angle) * ry))
	_poly(pts, fill, outline, 2.0)


func _poly(points: PackedVector2Array, fill: Color, outline: Color, width: float) -> void:
	if points.size() < 3:
		return
	draw_colored_polygon(points, fill)
	var closed: PackedVector2Array = points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, outline, width, true)
