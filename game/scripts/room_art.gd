class_name RoomArt
extends Node2D
## Paints the walls, the tiled floor and the dashed "coming soon" boxes.

const WIDTH := 450.0
const FLOOR_TOP := 150.0
const FLOOR_BOTTOM := 2000.0  # goes far down so tall phones never show a gap

var locked_equipment: Array[EquipmentData] = []


func _draw() -> void:
	draw_rect(Rect2(0, 0, WIDTH, FLOOR_TOP), Palette.GRAPE)
	for i in 11:
		draw_rect(Rect2(10 + i * 40, 106, 20, 34), Color(Palette.GRAPE_STRIPE, 0.6))
	draw_rect(Rect2(0, 140, WIDTH, 10), Palette.GRAPE_DARK)
	_poster(Vector2(215, 123), "LIFT", Palette.YELLOW, Palette.INK, -0.07)
	_poster(Vector2(320, 123), "SWOLE", Palette.HOT_PINK, Color.WHITE, 0.09)

	draw_rect(Rect2(0, FLOOR_TOP, WIDTH, FLOOR_BOTTOM - FLOOR_TOP), Palette.TILE)
	for row in int((FLOOR_BOTTOM - FLOOR_TOP) / 30):
		for column in 15:
			if (row + column) % 2 == 0:
				draw_rect(Rect2(column * 30, FLOOR_TOP + row * 30, 30, 30), Palette.TILE_LIGHT)
	draw_rect(Rect2(0, FLOOR_TOP, WIDTH, 10), Color(0, 0, 0, 0.08))
	# Shabby starter-gym details: a cracked tile.
	draw_rect(Rect2(180, 510, 30, 30), Color("F2B79A"))
	draw_polyline([Vector2(184, 514), Vector2(194, 524), Vector2(190, 532), Vector2(204, 538)], Color("C98C70"), 2.0, true)

	for item in locked_equipment:
		_locked_box(item)


func _poster(center: Vector2, words: String, color: Color, text_color: Color, angle: float) -> void:
	draw_set_transform(center, angle)
	draw_rect(Rect2(-22, -12, 44, 24), Palette.INK)
	draw_rect(Rect2(-19.5, -9.5, 39, 19), color)
	_centered_text(Vector2(0, 4), words, 10, text_color)
	draw_set_transform(Vector2.ZERO)


func _locked_box(item: EquipmentData) -> void:
	var box := item.area
	var line := Color(Palette.INK, 0.35)
	draw_rect(box, Color(1, 1, 1, 0.25))
	var corners := [box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)]
	for i in 4:
		draw_dashed_line(corners[i], corners[(i + 1) % 4], line, 2.5, 7.0)
	var center := box.get_center()
	var lock := preload("res://assets/icons/lock.png")
	var lock_size := lock.get_size() / 3.0 * 0.7
	draw_texture_rect(lock, Rect2(center - lock_size / 2 - Vector2(0, 8), lock_size), false, Color(1, 1, 1, 0.8))
	_centered_text(center + Vector2(0, 22), "Lv %d" % item.unlock_level, 13, Color(Palette.INK, 0.6))


func _centered_text(at: Vector2, words: String, size: int, color: Color) -> void:
	var font := preload("res://assets/fonts/fredoka_semibold.tres")
	draw_string(font, at - Vector2(100, 0), words, HORIZONTAL_ALIGNMENT_CENTER, 200, size, color)
