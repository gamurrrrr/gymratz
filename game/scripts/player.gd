class_name Player
extends CharacterBody2D
## You! Walks with the joystick, the arrow keys or W A S D.

var joystick: Joystick
var carried := 0:
	set(value):
		carried = value
		_show_carried()

var _rig := CharacterRig.create("you", 0.64)
var _stack := Node2D.new()


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	var feet := CollisionShape2D.new()
	feet.shape = CircleShape2D.new()
	feet.shape.radius = 11.0
	add_child(feet)
	add_child(_rig)
	add_child(_stack)


func _physics_process(_delta: float) -> void:
	var direction := _keyboard_direction()
	if direction == Vector2.ZERO and joystick:
		direction = joystick.direction
	velocity = direction * GameState.balance.walk_speed
	move_and_slide()
	_rig.pose = CharacterRig.Pose.WALK if direction.length() > 0.1 else CharacterRig.Pose.IDLE


func can_carry_more() -> bool:
	return carried < GameState.balance.carry_limit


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
		icon.position = Vector2(0, -84 - i * 13)
		_stack.add_child(icon)
