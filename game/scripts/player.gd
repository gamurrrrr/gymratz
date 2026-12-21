class_name Player
extends CharacterBody2D
## You! Walks with the joystick, the arrow keys or W A S D.

var joystick: Joystick
var view := Standee.new()
var carried := 0:
	set(value):
		carried = value
		_show_carried()

var _rig := CharacterRig.create("you", 0.76)
var _stack := Node2D.new()
var _speed_trail := CPUParticles2D.new()


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	var feet := CollisionShape2D.new()
	feet.shape = CircleShape2D.new()
	feet.shape.radius = 11.0
	add_child(feet)
	_setup_speed_trail()
	view.rig = _rig
	for part: Node2D in [_speed_trail, _rig, _stack]:
		view.add_child(part)


func _physics_process(_delta: float) -> void:
	var direction := _keyboard_direction()
	if direction == Vector2.ZERO and joystick:
		direction = joystick.direction
	velocity = Iso.walk_direction(direction) * GameState.walk_speed()
	move_and_slide()
	var walking := direction.length() > 0.1
	_rig.pose = CharacterRig.Pose.WALK if walking else CharacterRig.Pose.IDLE
	_speed_trail.emitting = walking and GameState.boost(SupplementData.Effect.WALK_SPEED) > 1.0


func can_carry_more() -> bool:
	return carried < GameState.carry_limit()


func _keyboard_direction() -> Vector2:
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	direction.x += float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	direction.y += float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	return direction.limit_length(1.0)


# Carried dumbbells float in a little pile above your head.
func _show_carried() -> void:
	for old in _stack.get_children():
		old.queue_free()
	for i in carried:
		var icon := Sprite2D.new()
		icon.texture = preload("res://assets/icons/dumbbell.png")
		icon.scale = Vector2.ONE * CharacterRig.ART_SCALE * 0.8
		icon.position = Vector2(0, -98 - i * 13)
		_stack.add_child(icon)


# Blue streaks behind you while Pre-Workout is working.
func _setup_speed_trail() -> void:
	_speed_trail.emitting = false
	_speed_trail.local_coords = false
	_speed_trail.amount = 24
	_speed_trail.lifetime = 0.4
	_speed_trail.position = Vector2(0, -28)
	_speed_trail.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_speed_trail.emission_rect_extents = Vector2(12, 26)
	_speed_trail.gravity = Vector2.ZERO
	_speed_trail.scale_amount_min = 3.0
	_speed_trail.scale_amount_max = 7.0
	_speed_trail.color_ramp = Gradient.new()
	_speed_trail.color_ramp.set_color(0, Palette.SKY)
	_speed_trail.color_ramp.set_color(1, Color(Palette.SKY, 0.0))
