class_name CharacterRig
extends Node2D
## A paper puppet. It loads a character's separate pieces (head, arms, legs...)
## and wiggles them. Every person in the gym uses this same script.

enum Pose { IDLE, WALK, WORKOUT }

const ART_SCALE := 1.0 / 3.0  # pictures are saved 3x bigger to stay sharp

var pose := Pose.IDLE
var _parts := {}
var _home := {}
var _time := 0.0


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

	for part: Dictionary in data.parts:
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


func _process(delta: float) -> void:
	_time += delta
	var bob := 0.0
	var step := 0.0
	var arm_angle := 0.0
	var arms_up := false
	match pose:
		Pose.IDLE:
			bob = sin(_time * 3.0) * 1.0
		Pose.WALK:
			step = sin(_time * 13.0)
			bob = -absf(step) * 3.0
			arm_angle = step * 0.35
		Pose.WORKOUT:
			bob = sin(_time * 6.0) * 2.0
			arms_up = true

	_set_part("leg_l", Vector2(0, -maxf(step, 0.0) * 6.0), 0.0)
	_set_part("leg_r", Vector2(0, minf(step, 0.0) * 6.0), 0.0)
	_set_part("body", Vector2(0, bob * 0.5), 0.0)
	_set_part("extras", Vector2(0, bob * 0.5), 0.0)
	_set_part("head", Vector2(0, bob), step * 0.04)
	_set_part("hair_back", Vector2(0, bob), step * 0.04)
	var pump := 2.3 + sin(_time * 6.0) * 0.35
	_set_part("arm_l", Vector2(0, bob * 0.5), pump if arms_up else arm_angle)
	_set_part("arm_r", Vector2(0, bob * 0.5), -pump if arms_up else arm_angle)


func _set_part(part_name: String, shift: Vector2, angle: float) -> void:
	if _parts.has(part_name):
		_parts[part_name].position = _home[part_name] + shift
		_parts[part_name].rotation = angle
