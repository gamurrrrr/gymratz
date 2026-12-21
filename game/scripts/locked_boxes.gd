class_name LockedBoxes
extends Node2D
## The dashed "coming soon" boxes on the floor, where new machines will go.

var items: Array[EquipmentData] = []


func _draw() -> void:
	for item in items:
		_locked_box(item)


func _locked_box(item: EquipmentData) -> void:
	var corners := Iso.corners(item.area)
	draw_colored_polygon(corners, Color(1, 1, 1, 0.3))
	for i in 4:
		draw_dashed_line(corners[i], corners[(i + 1) % 4], Color(Palette.INK, 0.45), 2.5, 7.0)
	var center := Iso.to_screen(item.area.get_center())
	var lock := preload("res://assets/icons/lock.png")
	var lock_size := lock.get_size() * CharacterRig.ART_SCALE * 0.75
	draw_texture_rect(lock, Rect2(center - lock_size / 2 - Vector2(0, 9), lock_size), false, Color(1, 1, 1, 0.9))
	var font := preload("res://assets/fonts/fredoka_semibold.tres")
	draw_string(font, center + Vector2(-100, 21), "Lv %d" % item.unlock_level, HORIZONTAL_ALIGNMENT_CENTER, 200, 14, Color(Palette.INK, 0.7))
