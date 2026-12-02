class_name StageArt
extends Control

## Daylight teahouse courtyard. Shapes only: no lettering on the set.


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var s: Vector2 = size
	if s.x < 64.0 or s.y < 64.0:
		return
	var horizon: float = s.y * 0.64
	_sky(s, horizon)
	_sun(s)
	_clouds(s)
	_wall(s, horizon)
	_roof(s)
	_moon_gate(s, horizon)
	_pillars(s, horizon)
	_pine(Vector2(s.x * 0.30, horizon))
	_lantern(Vector2(s.x * 0.22, s.y * 0.20))
	_lantern(Vector2(s.x * 0.78, s.y * 0.20))
	_court(s, horizon)


func _sky(s: Vector2, horizon: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, s), FolkPalette.SKY_LIGHT)
	draw_rect(Rect2(0.0, 0.0, s.x, horizon * 0.42), FolkPalette.SKY)


func _sun(s: Vector2) -> void:
	var center: Vector2 = Vector2(s.x * 0.62, s.y * 0.13)
	draw_circle(center, 46.0, FolkPalette.GOLD)
	draw_arc(center, 58.0, 0.0, TAU, 40, FolkPalette.CINNABAR, 3.0, true)


func _clouds(s: Vector2) -> void:
	_cloud(Vector2(s.x * 0.16, s.y * 0.10), 1.1)
	_cloud(Vector2(s.x * 0.40, s.y * 0.07), 0.8)
	_cloud(Vector2(s.x * 0.84, s.y * 0.11), 0.95)


func _cloud(center: Vector2, scale: float) -> void:
	draw_circle(center, 26.0 * scale, FolkPalette.CLOUD)
	draw_circle(center + Vector2(28.0 * scale, 6.0 * scale), 20.0 * scale, FolkPalette.CLOUD)
	draw_circle(center + Vector2(-24.0 * scale, 8.0 * scale), 16.0 * scale, FolkPalette.CLOUD)


func _wall(s: Vector2, horizon: float) -> void:
	draw_rect(Rect2(0.0, s.y * 0.20, s.x, horizon - s.y * 0.20), FolkPalette.WALL)
	draw_rect(Rect2(0.0, horizon - 10.0, s.x, 10.0), FolkPalette.WOOD)


func _roof(s: Vector2) -> void:
	var y: float = s.y * 0.16
	var eave: PackedVector2Array = PackedVector2Array([
		Vector2(0.0, y + 28.0),
		Vector2(s.x, y + 28.0),
		Vector2(s.x, y + 8.0),
		Vector2(0.0, y + 8.0),
	])
	_poly(eave, FolkPalette.TILE_DARK, FolkPalette.LACQUER, 2.0)
	var tiles: PackedVector2Array = PackedVector2Array([
		Vector2(-20.0, y + 8.0),
		Vector2(s.x + 20.0, y + 8.0),
		Vector2(s.x * 0.86, y - 36.0),
		Vector2(s.x * 0.14, y - 36.0),
	])
	_poly(tiles, FolkPalette.TILE, FolkPalette.TILE_DARK, 2.0)
	draw_rect(Rect2(s.x * 0.14, y - 44.0, s.x * 0.72, 10.0), FolkPalette.GOLD)


func _moon_gate(s: Vector2, horizon: float) -> void:
	var center: Vector2 = Vector2(s.x * 0.50, horizon - 120.0)
	draw_circle(center, 118.0, FolkPalette.STONE)
	draw_arc(center, 118.0, 0.0, TAU, 48, FolkPalette.WOOD, 8.0, true)
	draw_circle(center, 96.0, FolkPalette.SKY_LIGHT)
	draw_circle(center + Vector2(0.0, 20.0), 18.0, FolkPalette.GOLD)


func _pillars(s: Vector2, horizon: float) -> void:
	_pillar(Vector2(s.x * 0.36, horizon), 150.0)
	_pillar(Vector2(s.x * 0.64, horizon), 150.0)


func _pillar(foot: Vector2, height: float) -> void:
	var body: PackedVector2Array = PackedVector2Array([
		foot + Vector2(-16.0, -height),
		foot + Vector2(16.0, -height),
		foot + Vector2(18.0, 0.0),
		foot + Vector2(-18.0, 0.0),
	])
	_poly(body, FolkPalette.CINNABAR, FolkPalette.LACQUER, 2.0)
	draw_rect(Rect2(foot + Vector2(-26.0, -height - 12.0), Vector2(52.0, 14.0)), FolkPalette.GOLD)


func _pine(foot: Vector2) -> void:
	var trunk: PackedVector2Array = PackedVector2Array([
		foot + Vector2(-8.0, -70.0),
		foot + Vector2(8.0, -70.0),
		foot + Vector2(6.0, 0.0),
		foot + Vector2(-6.0, 0.0),
	])
	_poly(trunk, FolkPalette.WOOD, FolkPalette.LACQUER, 2.0)
	draw_circle(foot + Vector2(0.0, -110.0), 46.0, FolkPalette.PINE)
	draw_circle(foot + Vector2(-28.0, -78.0), 32.0, FolkPalette.PINE_DEEP)
	draw_circle(foot + Vector2(30.0, -84.0), 34.0, FolkPalette.PINE)


func _lantern(anchor: Vector2) -> void:
	draw_line(anchor, anchor + Vector2(0.0, 16.0), FolkPalette.GOLD_DEEP, 2.0, true)
	var body: PackedVector2Array = PackedVector2Array([
		anchor + Vector2(-16.0, 20.0),
		anchor + Vector2(16.0, 20.0),
		anchor + Vector2(12.0, 58.0),
		anchor + Vector2(-12.0, 58.0),
	])
	_poly(body, FolkPalette.CINNABAR, FolkPalette.GOLD, 2.0)
	draw_rect(Rect2(anchor + Vector2(-18.0, 16.0), Vector2(36.0, 6.0)), FolkPalette.GOLD)


func _court(s: Vector2, horizon: float) -> void:
	draw_rect(Rect2(0.0, horizon, s.x, s.y - horizon), FolkPalette.STONE)
	var runner: PackedVector2Array = PackedVector2Array([
		Vector2(s.x * 0.38, horizon),
		Vector2(s.x * 0.62, horizon),
		Vector2(s.x * 0.70, s.y),
		Vector2(s.x * 0.30, s.y),
	])
	_poly(runner, FolkPalette.STONE_DARK, FolkPalette.STONE_DARK, 1.0)
	draw_circle(Vector2(s.x * 0.50, horizon + 36.0), 28.0, FolkPalette.CINNABAR)
	draw_circle(Vector2(s.x * 0.50, horizon + 36.0), 16.0, FolkPalette.GOLD)


func _poly(points: PackedVector2Array, fill: Color, outline: Color, width: float) -> void:
	if points.size() < 3:
		return
	draw_colored_polygon(points, fill)
	var closed: PackedVector2Array = points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, outline, width, true)
