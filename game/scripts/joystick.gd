class_name Joystick
extends Node2D
## Press and drag anywhere to walk. Shows a soft circle under your thumb.
## (Phone touches count as mouse presses in Godot, so this handles both.)

const REACH := 42.0

var direction := Vector2.ZERO
var _start := Vector2.ZERO
var _held := false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_held = event.pressed
		_start = event.position
		direction = Vector2.ZERO
		queue_redraw()
	elif event is InputEventMouseMotion and _held:
		direction = ((event.position - _start) / REACH).limit_length(1.0)
		queue_redraw()


## Lets go of the stick, e.g. when a menu opens on top of the game.
func release() -> void:
	_held = false
	direction = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if not _held:
		return
	draw_circle(_start, REACH, Color(1, 1, 1, 0.35))
	draw_arc(_start, REACH, 0, TAU, 48, Color(Palette.INK, 0.5), 3.0, true)
	var knob := _start + direction * REACH * 0.7
	draw_circle(knob, 20, Color.WHITE)
	draw_arc(knob, 20, 0, TAU, 32, Palette.INK, 3.0, true)
