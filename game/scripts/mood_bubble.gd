class_name MoodBubble
extends Node2D
## The face and bar over someone waiting in a queue. The face changes shape as
## well as colour, so it's clear for colour-blind players too.

const OKAY_BELOW := 0.66
const ANNOYED_BELOW := 0.33

var _patience := 1.0


func _init() -> void:
	z_index = 20
	hide()


func show_patience(patience: float) -> void:
	_patience = clampf(patience, 0.0, 1.0)
	show()
	queue_redraw()


func _draw() -> void:
	var color := Palette.GREEN
	var smile := 1.0
	if _patience < ANNOYED_BELOW:
		color = Palette.RED
		smile = -1.0
	elif _patience < OKAY_BELOW:
		color = Palette.YELLOW
		smile = 0.0
	draw_circle(Vector2(0, -6), 11.0, Palette.INK)
	draw_circle(Vector2(0, -6), 9.0, color)
	for side: float in [-1.0, 1.0]:
		draw_circle(Vector2(3.4 * side, -8), 1.5, Palette.INK)
		if smile < 0.0:
			draw_line(Vector2(6 * side, -13), Vector2(2 * side, -11), Palette.INK, 1.6, true)
	var mouth := PackedVector2Array()
	for i in 7:
		var x := lerpf(-4.0, 4.0, i / 6.0)
		mouth.append(Vector2(x, -2.5 + smile * (1.5 - x * x / 6.0)))
	draw_polyline(mouth, Palette.INK, 1.8, true)
	draw_rect(Rect2(-13, 7, 26, 7), Palette.INK)
	draw_rect(Rect2(-11, 9, 22 * _patience, 3), color)
