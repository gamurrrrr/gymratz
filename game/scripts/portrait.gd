class_name Portrait
extends Button
## Your face in a yellow circle. Tap it to change your look.

var _face := Control.new()
var _rig := CharacterRig.create("you", 0.8)


func _ready() -> void:
	flat = true
	focus_mode = FOCUS_NONE
	pressed.connect(Sound.play.bind("tap"))
	# The circle cuts off everything of you that sticks out.
	_face.clip_children = CLIP_CHILDREN_AND_DRAW
	_face.mouse_filter = MOUSE_FILTER_IGNORE
	_face.set_anchors_preset(PRESET_FULL_RECT)
	_face.draw.connect(func() -> void: _face.draw_circle(size / 2, 25.0, Palette.YELLOW, true, -1.0, true))
	add_child(_face)
	_rig.position = Vector2(30, 91)
	_face.add_child(_rig)


func _draw() -> void:
	draw_circle(size / 2, 30.0, Palette.INK, true, -1.0, true)
	draw_circle(size / 2, 27.0, Color.WHITE, true, -1.0, true)
