extends Node
## Starts the game: gym floor + joystick + top bar, plus the test-only bug button.

const COLUMN_WIDTH := 450.0
const FEEDBACK_SCRIPT := "res://scripts/debug/feedback.gd"

var _gym := Gym.new()
var _hud := Hud.new()


func _ready() -> void:
	add_child(_gym)
	var layer := CanvasLayer.new()
	add_child(layer)
	var joystick := Joystick.new()
	layer.add_child(joystick)
	layer.add_child(_hud)
	_gym.player.joystick = joystick

	get_viewport().size_changed.connect(_center_column)
	_center_column()

	# The bug button only exists in test builds. Real players never see it.
	if OS.is_debug_build():
		var feedback: CanvasLayer = load(FEEDBACK_SCRIPT).new()
		feedback.opened.connect(joystick.release)
		add_child(feedback)


# On a wide computer screen, keep the phone-shaped game in the middle.
func _center_column() -> void:
	var left := maxf(0.0, (get_viewport().get_visible_rect().size.x - COLUMN_WIDTH) / 2.0)
	_gym.position.x = left
	_hud.position.x = left
