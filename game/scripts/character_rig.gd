class_name CharacterRig
extends Node2D
## A paper puppet. It loads a character's separate pieces (head, arms, legs...)
## and wiggles them. Every person in the gym uses this same script.

enum Pose { IDLE, WALK, LIFT, FLEX, SQUAT, DEADLIFT, PRESS }

const ART_SCALE := 1.0 / 3.0  # pictures are saved 3x bigger to stay sharp

var pose := Pose.IDLE
var press_height := 0.0  # for PRESS: 0 is on the chest, 1 is all the way up
var _parts := {}
var _home := {}
var _time := 0.0
var _prop := Sprite2D.new()  # what they hold, like a barbell


static func create(character_id: String, size := 0.6) -> CharacterRig:
	var rig := CharacterRig.new()
	rig._load_parts(character_id, size)
	return rig


func _load_parts(character_id: String, size: float) -> void:
	var folder := "res://assets/characters/%s/" % character_id
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder + "rig.json"))
	scale = Vector2.ONE * size * float(data.height)

	var shadow := Sprite2D.new()
	shadow.texture = preload("res://assets/icons/shadow.png")
	shadow.scale = Vector2.ONE * ART_SCALE
	add_child(shadow)

	_prop.scale = Vector2.ONE * ART_SCALE
	_prop.hide()
	for part: Dictionary in data.parts:
		if part.name == "head":
			add_child(_prop)  # in front of the body, but behind the face
		var pivot := Vector2(part.pivot[0], part.pivot[1])
		var origin := Vector2(part.origin[0], part.origin[1])
		var sprite := Sprite2D.new()
		sprite.texture = load(folder + part.name + ".png")
		sprite.centered = false
		sprite.scale = Vector2.ONE * ART_SCALE
		sprite.position = pivot
		sprite.offset = (origin - pivot) / ART_SCALE
		add_child(sprite)
		_parts[part.name] = sprite
		_home[part.name] = pivot


## Puts an icon in their hands, for example "barbell". Use "" to put it down.
func hold(icon_name: String) -> void:
	_prop.visible = icon_name != ""
	if icon_name:
		_prop.texture = load("res://assets/icons/%s.png" % icon_name)


func _process(delta: float) -> void:
	_time += delta
	var bob := 0.0
	var step := 0.0
	var crouch := 0.0  # how far the knees are bent
	var left_arm := 0.0
	var right_arm := 0.0
	var effort := sin(_time * 5.0)  # swings between -1 and 1
	match pose:
		Pose.IDLE:
			bob = sin(_time * 3.0) * 1.0
		Pose.WALK:
			step = sin(_time * 13.0)
			bob = -absf(step) * 3.0
			left_arm = step * 0.35
			right_arm = left_arm
		Pose.LIFT:
			bob = effort * 2.0
			left_arm = 2.3 + effort * 0.35
			right_arm = -left_arm
			_prop.position = Vector2(0, -92 - effort * 8.0)
		Pose.FLEX:
			bob = sin(_time * 3.0) * 1.5
			left_arm = 2.5 if sin(_time * 1.5) > 0.0 else 0.3
			right_arm = -2.8 + left_arm
		Pose.SQUAT:
			crouch = (effort + 1.0) * 5.0
			left_arm = 2.4
			right_arm = -left_arm
			_prop.position = Vector2(0, -62 + crouch)
		Pose.PRESS:  # lying on the bench, seen from above
			left_arm = lerpf(1.7, 2.3, press_height) + effort * 0.04
			right_arm = -left_arm
		Pose.DEADLIFT:
			crouch = (effort + 1.0) * 5.0
			_prop.position = Vector2(0, -34 + crouch * 2.4)

	var hips := bob * 0.5 + crouch
	_set_part("leg_l", Vector2(0, crouch - maxf(step, 0.0) * 6.0), 0.0)
	_set_part("leg_r", Vector2(0, crouch + minf(step, 0.0) * 6.0), 0.0)
	for leg in ["leg_l", "leg_r"]:
		_parts[leg].scale.y = ART_SCALE * (1.0 - crouch / 32.0)
	_set_part("body", Vector2(0, hips), 0.0)
	_set_part("extras", Vector2(0, hips), 0.0)
	_set_part("head", Vector2(0, bob + crouch), step * 0.04)
	_set_part("hair_back", Vector2(0, bob + crouch), step * 0.04)
	_set_part("arm_l", Vector2(0, hips), left_arm)
	_set_part("arm_r", Vector2(0, hips), right_arm)


func _set_part(part_name: String, shift: Vector2, angle: float) -> void:
	if _parts.has(part_name):
		_parts[part_name].position = _home[part_name] + shift
		_parts[part_name].rotation = angle
