class_name BugButton
extends TextureButton
## The floating ladybug. Tap to open the feedback box, or drag it out of the way.

signal tapped

const DRAG_START := 8.0

var _pressed_at := Vector2.ZERO
var _grab := Vector2.ZERO
var _holding := false
var _dragging := false


func _init() -> void:
	texture_normal = preload("res://assets/icons/bug.png")
	ignore_texture_size = true
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	size = Vector2(48, 48)
	tooltip_text = "Send feedback (F1)"
	focus_mode = FOCUS_NONE


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_holding = true
			_dragging = false
			_pressed_at = event.global_position
			_grab = event.global_position - global_position
		elif _holding:
			_holding = false
			if not _dragging:
				tapped.emit()
	elif event is InputEventMouseMotion and _holding:
		if event.global_position.distance_to(_pressed_at) > DRAG_START:
			_dragging = true
		if _dragging:
			global_position = event.global_position - _grab
			keep_on_screen()


func keep_on_screen() -> void:
	position = position.clamp(Vector2.ZERO, (get_viewport_rect().size - size).max(Vector2.ZERO))
