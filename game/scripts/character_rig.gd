class_name CharacterRig
extends Node2D
## A paper puppet. It loads a character's separate pieces (head, arms, legs...)
## and wiggles them. Every person in the gym uses this same script.

enum Pose { IDLE, WALK, LIFT, FLEX, SQUAT, DEADLIFT, PRESS }

const WARDROBE := "res://assets/wardrobe/"
const ART_SCALE := 1.0 / 3.0  # pictures are saved 3x bigger to stay sharp

var pose := Pose.IDLE
var press_height := 0.0  # for PRESS: 0 is on the chest, 1 is all the way up
static var _wardrobe := {}  # where each piece of the player goes
var _parts := {}
var _home := {}
var _time := 0.0
var _prop := Sprite2D.new()  # what they hold, like a barbell


## Use "you" for the player, who wears what they picked on the Your Look page.
static func create(character_id: String, size := 0.6) -> CharacterRig:
	var rig := CharacterRig.new()
	if character_id == "you":
		rig.dress(GameState.look, size)
		GameState.look_changed.connect(rig._change_clothes.bind(size))
	else:
		var folder := "res://assets/characters/%s/" % character_id
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder + "rig.json"))
		for part: Dictionary in data.parts:
			part.picture = folder + part.name + ".png"
		rig._build(data.parts, size * float(data.height))
	return rig


func _change_clothes(size: float) -> void:
	dress(GameState.look, size)


## Puts on a skin tone, hairstyle, outfit and body build (in that order, see LookData.Kind).
func dress(look: Array[String], size: float) -> void:
	if _wardrobe.is_empty():
		_wardrobe = JSON.parse_string(FileAccess.get_file_as_string(WARDROBE + "layout.json"))
	var files := {"hair_back": "hair_back/" + look[1]}
	for part in ["leg_l", "leg_r", "body", "arm_l", "arm_r", "extras"]:
		files[part] = "%s/%s_%s" % [look[2], look[0], part]
	files["head"] = "head/" + look[0]
	files["hair"] = "hair/" + look[1]
	var parts := []
	for part: String in files:
		if _wardrobe.has(files[part]):  # not every hairstyle has a back, for example
			parts.append({"name": part, "picture": WARDROBE + files[part] + ".png", "pivot": _wardrobe[files[part]].pivot, "origin": _wardrobe[files[part]].origin})
	_build(parts, size)
	# The body build stretches the pictures sideways, and moves the arms and legs along.
	var build := GameState.find_look(look[3])
	var widths := {"body": build.trunk, "extras": build.trunk, "arm_l": build.arms, "arm_r": build.arms, "leg_l": build.legs, "leg_r": build.legs}
	for part: String in widths:
		if _parts.has(part):
			_parts[part].scale.x = ART_SCALE * widths[part]
			_home[part].x *= build.trunk


# Parts are listed from back to front.
func _build(parts: Array, size: float) -> void:
	for old in get_children():
		remove_child(old)
		if old != _prop:
			old.queue_free()
	_parts.clear()
	_home.clear()
	scale = Vector2.ONE * size

	var shadow := Sprite2D.new()
	shadow.texture = preload("res://assets/icons/shadow.png")
	shadow.scale = Vector2.ONE * ART_SCALE
	add_child(shadow)

	_prop.scale = Vector2.ONE * ART_SCALE
	if _prop.texture == null:
		_prop.hide()
	for part: Dictionary in parts:
		if part.name == "head":
			add_child(_prop)  # in front of the body, but behind the face
		var pivot := Vector2(part.pivot[0], part.pivot[1])
		var origin := Vector2(part.origin[0], part.origin[1])
		var sprite := Sprite2D.new()
		sprite.texture = load(part.picture)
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
	_set_part("hair", Vector2(0, bob + crouch), step * 0.04)
	_set_part("hair_back", Vector2(0, bob + crouch), step * 0.04)
	_set_part("arm_l", Vector2(0, hips), left_arm)
	_set_part("arm_r", Vector2(0, hips), right_arm)


func _set_part(part_name: String, shift: Vector2, angle: float) -> void:
	if _parts.has(part_name):
		_parts[part_name].position = _home[part_name] + shift
		_parts[part_name].rotation = angle
