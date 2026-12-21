class_name ProblemPointer
extends Node2D
## A red "!" at the edge of the screen, pointing to a member who needs you while
## they are out of view.

const EDGE := Vector2(44, 44)

var gym: Gym


func _init() -> void:
	hide()


func _process(_delta: float) -> void:
	var target: Variant = gym.problem_spot()
	hide()
	if target == null:
		return
	var screen := get_viewport_rect().size
	var on_screen: Vector2 = gym.view.get_global_transform_with_canvas() * target
	var safe := Rect2(0, GymCamera.TOP_BAR, screen.x, screen.y - GymCamera.TOP_BAR - GymCamera.BOTTOM_BAR)
	if safe.has_point(on_screen):
		return
	show()
	safe = safe.grow_individual(-EDGE.x, -EDGE.y, -EDGE.x, -EDGE.y)
	position = on_screen.clamp(safe.position, safe.end)
	rotation = position.angle_to_point(on_screen)
	scale = Vector2.ONE * (1.0 + 0.1 * sin(Time.get_ticks_msec() / 140.0))
	queue_redraw()


func _draw() -> void:
	draw_colored_polygon([Vector2(8, -21), Vector2(8, 21), Vector2(38, 0)], Palette.INK)
	draw_colored_polygon([Vector2(8, -15), Vector2(8, 15), Vector2(31, 0)], Palette.RED)
	draw_circle(Vector2.ZERO, 20.0, Palette.INK, true, -1.0, true)
	draw_circle(Vector2.ZERO, 17.0, Palette.RED, true, -1.0, true)
	draw_set_transform(Vector2.ZERO, -rotation)  # keep the "!" upright
	draw_rect(Rect2(-2.5, -11, 5, 12), Color.WHITE)
	draw_circle(Vector2(0, 7), 3.2, Color.WHITE, true, -1.0, true)
