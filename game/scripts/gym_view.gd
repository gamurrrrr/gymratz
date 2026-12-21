class_name GymView
extends Node2D
## Everything you see of the gym: the room, the machines and the people.
## The Gym decides what happens; this only draws it from the diagonal angle.

const FOLDER := "res://assets/gym/"

var _floor := Node2D.new()  # flat things, always below everyone's feet
var _standing := Node2D.new()  # sorted so whoever is lower on screen is in front
var _locked := LockedBoxes.new()
var _machines := {}  # equipment id -> its MachineView
var _layout: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FOLDER + "layout.json"))
var _you: Standee


static func picture(file: String) -> Texture2D:
	return load(FOLDER + file + ".png")


func _init() -> void:
	add_child(_glow())
	var room := Sprite2D.new()
	room.texture = picture(_layout.room.picture)
	room.centered = false
	room.scale = Vector2.ONE * CharacterRig.ART_SCALE
	room.position = Vector2(_layout.room.corner[0], _layout.room.corner[1])
	add_child(room)
	add_child(_floor)
	add_child(_locked)
	_standing.y_sort_enabled = true
	add_child(_standing)


func _process(delta: float) -> void:
	for machine: MachineView in _machines.values():
		machine.fade_if_hiding(_you.position, delta)


func add(view: Standee) -> void:
	_standing.add_child(view)


func add_player(player: Player) -> void:
	_you = player.view
	add(_you)
	add_child(GymCamera.new(_you))


func show_machine(item: EquipmentData, level: int) -> void:
	if not _machines.has(item.id):
		var machine := MachineView.new()
		_machines[item.id] = machine
		_floor.add_child(machine.flat)
		_standing.add_child(machine)
	_machines[item.id].show_pictures(_layout["%s_%d" % [item.id, level]])


func show_locked(items: Array[EquipmentData]) -> void:
	_locked.items = items
	_locked.queue_redraw()


## Words that pop up this high above a spot on the floor.
func shout(spot: Vector2, height: float, words: String, color: Color, size := 16, stay := 0.0) -> void:
	PopText.show_at(self, Iso.to_screen(spot) - Vector2(0, height), words, color, size, stay)


func dust(area: Rect2) -> void:
	Poof.dust(self, Iso.to_screen(area.get_center()), Iso.PLAN.basis_xform(area.size).abs() + Vector2(20, 20))


func new_dumbbell() -> Standee:
	var view := Standee.new()
	var sprite := Sprite2D.new()
	sprite.texture = picture("dumbbell")
	sprite.scale = Vector2.ONE * CharacterRig.ART_SCALE
	view.add_child(sprite)
	add(view)
	return view


# A soft light behind the room, so it doesn't float in one flat colour.
func _glow() -> Sprite2D:
	var light := GradientTexture2D.new()
	light.fill = GradientTexture2D.FILL_RADIAL
	light.fill_from = Vector2(0.5, 0.5)
	light.fill_to = Vector2(1.0, 0.5)
	light.gradient = Gradient.new()
	light.gradient.set_color(0, Color(Palette.GRAPE_STRIPE, 0.9))
	light.gradient.set_color(1, Color(Palette.GRAPE_STRIPE, 0.0))
	var glow := Sprite2D.new()
	glow.texture = light
	glow.scale = Vector2(24, 18)  # the texture is 64 pixels wide
	glow.position = GymCamera.ROOM.get_center()
	return glow
