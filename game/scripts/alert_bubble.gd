class_name AlertBubble
extends Node2D
## The red "!" that bounces over someone who needs you.

var _time := 0.0


func _init() -> void:
	z_index = 25


func _process(delta: float) -> void:
	_time += delta
	scale = Vector2.ONE * (1.0 + 0.12 * sin(_time * 7.0))


func _draw() -> void:
	draw_colored_polygon([Vector2(-7, 9), Vector2(7, 9), Vector2(0, 20)], Palette.INK)
	draw_circle(Vector2.ZERO, 15.0, Palette.INK)
	draw_circle(Vector2.ZERO, 12.5, Palette.RED)
	draw_rect(Rect2(-2, -8, 4, 9), Color.WHITE)
	draw_circle(Vector2(0, 5), 2.4, Color.WHITE)
