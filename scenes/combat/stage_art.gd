class_name StageArt
extends Control

## Flat daylight backdrop in the spirit of a Shanghai Animation nianhua print.
## Shapes only: no lettering, so the picture never invents fake characters.


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var size: Vector2 = get_size()
	if size.x < 32.0 or size.y < 32.0:
		return
	var horizon: float = size.y * 0.52
	_draw_sky(size, horizon)
	_draw_sun(size)
	_draw_clouds(size)
	_draw_ground(size, horizon)
	_draw_gate(Vector2(size.x * 0.50, horizon))
	_draw_doll(Vector2(size.x * 0.36, horizon))
	_draw_traveler(Vector2(size.x * 0.66, horizon))


func _draw_sky(size: Vector2, horizon: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), FolkPalette.SKY)
	draw_rect(Rect2(0.0, 0.0, size.x, horizon * 0.45), FolkPalette.SKY_DEEP)


func _draw_sun(size: Vector2) -> void:
	var center: Vector2 = Vector2(size.x * 0.68, size.y * 0.16)
	draw_circle(center, 42.0, FolkPalette.GOLD)
	draw_arc(center, 54.0, 0.0, TAU, 36, FolkPalette.CINNABAR, 4.0, true)


func _draw_clouds(size: Vector2) -> void:
	_cloud(Vector2(size.x * 0.16, size.y * 0.12), 1.15)
	_cloud(Vector2(size.x * 0.4, size.y * 0.08), 0.85)
	_cloud(Vector2(size.x * 0.62, size.y * 0.15), 1.0)


func _cloud(center: Vector2, scale: float) -> void:
	draw_circle(center, 28.0 * scale, FolkPalette.CLOUD)
	draw_circle(center + Vector2(30.0 * scale, 6.0 * scale), 22.0 * scale, FolkPalette.CLOUD)
	draw_circle(center + Vector2(-26.0 * scale, 8.0 * scale), 18.0 * scale, FolkPalette.CLOUD)
	draw_circle(center + Vector2(6.0 * scale, 16.0 * scale), 16.0 * scale, FolkPalette.CLOUD)


func _draw_ground(size: Vector2, horizon: float) -> void:
	draw_rect(Rect2(0.0, horizon, size.x, size.y - horizon), FolkPalette.GROUND)
	draw_rect(Rect2(0.0, horizon, size.x, 8.0), FolkPalette.GROUND_DEEP)
	var carpet: Vector2 = Vector2(size.x * 0.5, horizon + 36.0)
	draw_circle(carpet, 70.0, FolkPalette.CINNABAR)
	draw_circle(carpet, 46.0, FolkPalette.GOLD)


func _draw_gate(foot: Vector2) -> void:
	var pillar_h: float = 150.0
	var pillar_w: float = 22.0
	var gap: float = 64.0
	_rect(foot + Vector2(-gap, -pillar_h * 0.5), pillar_w, pillar_h, FolkPalette.CINNABAR, FolkPalette.INK)
	_rect(foot + Vector2(gap, -pillar_h * 0.5), pillar_w, pillar_h, FolkPalette.CINNABAR, FolkPalette.INK)
	var beam_y: float = -pillar_h - 8.0
	_rect(foot + Vector2(0.0, beam_y), gap * 2.0 + 70.0, 24.0, FolkPalette.CINNABAR_DEEP, FolkPalette.INK)
	_rect(foot + Vector2(0.0, beam_y - 22.0), gap * 2.0 + 96.0, 16.0, FolkPalette.GOLD, FolkPalette.INK)
	_rect(foot + Vector2(0.0, beam_y + 36.0), 58.0, 34.0, FolkPalette.PAPER, FolkPalette.INK)


func _draw_doll(foot: Vector2) -> void:
	var hip: Vector2 = foot + Vector2(0.0, -8.0)
	_rect(hip + Vector2(-16.0, -28.0), 16.0, 52.0, FolkPalette.CINNABAR_DEEP, FolkPalette.INK)
	_rect(hip + Vector2(16.0, -28.0), 16.0, 52.0, FolkPalette.CINNABAR_DEEP, FolkPalette.INK)
	var robe: PackedVector2Array = PackedVector2Array([
		hip + Vector2(-40.0, -108.0),
		hip + Vector2(40.0, -108.0),
		hip + Vector2(52.0, -8.0),
		hip + Vector2(-52.0, -8.0),
	])
	_poly(robe, FolkPalette.CINNABAR, FolkPalette.INK, 3.0)
	_rect(hip + Vector2(0.0, -70.0), 22.0, 30.0, FolkPalette.GOLD, FolkPalette.INK)
	var head: Vector2 = hip + Vector2(0.0, -132.0)
	draw_circle(head, 26.0, FolkPalette.SKIN)
	draw_arc(head, 26.0, 0.0, TAU, 32, FolkPalette.INK, 3.0, true)
	draw_line(head + Vector2(-10.0, -2.0), head + Vector2(-4.0, -2.0), FolkPalette.INK, 2.0, true)
	draw_line(head + Vector2(4.0, -2.0), head + Vector2(10.0, -2.0), FolkPalette.INK, 2.0, true)
	draw_arc(head + Vector2(0.0, 6.0), 6.0, 0.2, PI - 0.2, 8, FolkPalette.CINNABAR_DEEP, 2.0, true)
	_rect(head + Vector2(0.0, -30.0), 36.0, 10.0, FolkPalette.INK, FolkPalette.INK)


func _draw_traveler(foot: Vector2) -> void:
	var hip: Vector2 = foot + Vector2(0.0, -8.0)
	_rect(hip + Vector2(-14.0, -30.0), 14.0, 56.0, FolkPalette.INDIGO, FolkPalette.INK)
	_rect(hip + Vector2(14.0, -30.0), 14.0, 56.0, FolkPalette.INDIGO, FolkPalette.INK)
	var robe: PackedVector2Array = PackedVector2Array([
		hip + Vector2(-36.0, -112.0),
		hip + Vector2(36.0, -112.0),
		hip + Vector2(46.0, -6.0),
		hip + Vector2(-46.0, -6.0),
	])
	_poly(robe, FolkPalette.ROBE, FolkPalette.INK, 3.0)
	_rect(hip + Vector2(0.0, -78.0), 46.0, 12.0, FolkPalette.GOLD, FolkPalette.INK)
	var head: Vector2 = hip + Vector2(0.0, -136.0)
	draw_circle(head, 22.0, FolkPalette.SKIN)
	draw_arc(head, 22.0, 0.0, TAU, 28, FolkPalette.INK, 3.0, true)
	draw_line(head + Vector2(-8.0, -1.0), head + Vector2(-3.0, -1.0), FolkPalette.INK, 2.0, true)
	draw_line(head + Vector2(3.0, -1.0), head + Vector2(8.0, -1.0), FolkPalette.INK, 2.0, true)
	_rect(head + Vector2(0.0, -18.0), 28.0, 16.0, FolkPalette.INK, FolkPalette.INK)
	_rect(head + Vector2(0.0, -8.0), 52.0, 6.0, FolkPalette.INK, FolkPalette.INK)
	draw_line(hip + Vector2(34.0, -96.0), hip + Vector2(48.0, -8.0), FolkPalette.GROUND_DEEP, 4.0, true)


func _rect(center: Vector2, w: float, h: float, fill: Color, outline: Color) -> void:
	var pts: PackedVector2Array = PackedVector2Array([
		center + Vector2(-w * 0.5, -h * 0.5),
		center + Vector2(w * 0.5, -h * 0.5),
		center + Vector2(w * 0.5, h * 0.5),
		center + Vector2(-w * 0.5, h * 0.5),
	])
	_poly(pts, fill, outline, 3.0)


func _poly(points: PackedVector2Array, fill: Color, outline: Color, width: float) -> void:
	if points.size() < 3:
		return
	draw_colored_polygon(points, fill)
	var closed: PackedVector2Array = points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, outline, width, true)
