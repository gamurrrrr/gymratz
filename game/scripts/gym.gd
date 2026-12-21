class_name Gym
extends Node2D
## The gym floor: puts the equipment in place, and handles coins and dumbbells.

const EQUIPMENT_FOLDER := "res://data/equipment/"
const WALK_AREA := Rect2(14, 160, 422, 560)
const PICKUP_DISTANCE := 26.0
const RACK_SPOT := Vector2(225, 200)
const DUMBBELL_SPOTS := [
	Vector2(222, 300), Vector2(90, 360), Vector2(250, 480), Vector2(170, 620),
	Vector2(390, 340), Vector2(330, 520), Vector2(60, 520), Vector2(300, 250),
]

var player := Player.new()
var dumbbells: Array[Node2D] = []
var _people := Node2D.new()  # sorted so whoever is lower on screen is in front


func _ready() -> void:
	add_to_group("debug_info")
	var room := RoomArt.new()
	add_child(room)
	_people.y_sort_enabled = true
	add_child(_people)

	var origins: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/equipment/origins.json"))
	for item in _load_equipment():
		if item.unlock_level > GameState.gym_level:
			room.locked_equipment.append(item)
		else:
			_place(item, Vector2(origins[item.id][0], origins[item.id][1]))
	_add_walls()

	player.position = Vector2(225, 420)
	_people.add_child(player)

	var milo := Member.new()
	milo.paid.connect(func(amount: int, where: Vector2) -> void: spawn_coin(amount, where))
	milo.finished_workout.connect(_on_workout_finished)
	milo.left_dumbbell.connect(func(_where: Vector2) -> void: spawn_dumbbell())
	_people.add_child(milo)

	for i in GameState.balance.starting_dumbbells:
		spawn_dumbbell()


func _physics_process(_delta: float) -> void:
	for dumbbell in dumbbells.duplicate():
		if player.can_carry_more() and dumbbell.position.distance_to(player.position) < PICKUP_DISTANCE:
			player.carried += 1
			dumbbells.erase(dumbbell)
			dumbbell.queue_free()
			PopText.show_at(self, player.position + Vector2(0, -110), "Got it!", Palette.LIME, 14)
	if player.carried > 0 and player.position.distance_to(RACK_SPOT) < 48.0:
		var returned := player.carried
		player.carried = 0
		PopText.show_at(self, RACK_SPOT + Vector2(0, -40), "Racked!", Palette.GREEN)
		GameState.dumbbells_returned(returned)


func spawn_coin(value: int, from: Vector2) -> void:
	var landing := from + Vector2.from_angle(randf_range(0.0, PI)) * randf_range(18.0, 40.0)
	landing = landing.clamp(WALK_AREA.position + Vector2(10, 10), WALK_AREA.end - Vector2(10, 10))
	_people.add_child(Coin.create(value, from, landing, player))


## Drops a dumbbell on a random free spot. Does nothing if the floor is already full.
func spawn_dumbbell() -> void:
	if dumbbells.size() >= GameState.balance.max_dumbbells_on_floor:
		return
	var free_spots := DUMBBELL_SPOTS.filter(func(spot: Vector2) -> bool:
		return spot.distance_to(player.position) > 60.0 and dumbbells.all(func(d: Node2D) -> bool: return d.position != spot))
	if free_spots.is_empty():
		return
	var dumbbell := Sprite2D.new()
	dumbbell.texture = preload("res://assets/icons/dumbbell.png")
	dumbbell.scale = Vector2.ONE * CharacterRig.ART_SCALE
	dumbbell.position = free_spots.pick_random()
	_people.add_child(dumbbell)
	dumbbells.append(dumbbell)


## Extra facts the feedback button attaches to each report.
func debug_info() -> Dictionary:
	return {
		"Screen": "Gym floor",
		"Player position": "%d, %d" % [player.position.x, player.position.y],
		"Dumbbells carried / on floor": "%d / %d" % [player.carried, dumbbells.size()],
	}


func _on_workout_finished(where: Vector2) -> void:
	for i in GameState.balance.coins_per_workout:
		spawn_coin(GameState.balance.coin_value, where)


func _load_equipment() -> Array[EquipmentData]:
	var items: Array[EquipmentData] = []
	for file in ResourceLoader.list_directory(EQUIPMENT_FOLDER):
		items.append(load(EQUIPMENT_FOLDER + file))
	return items


func _place(item: EquipmentData, origin: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = item.texture
	sprite.centered = false
	sprite.scale = Vector2.ONE * CharacterRig.ART_SCALE
	if item.is_flat:
		sprite.position = item.area.position + origin
		add_child(sprite)
		move_child(sprite, 1)  # just above the floor, below everyone's feet
		return
	# Sort by the bottom edge, so you walk behind it from above and in front from below.
	var body := StaticBody2D.new()
	body.position = Vector2(item.area.position.x, item.solid.end.y)
	sprite.position = item.area.position + origin - body.position
	body.add_child(sprite)
	body.add_child(_box_shape(Rect2(item.solid.position - body.position, item.solid.size)))
	_people.add_child(body)


func _add_walls() -> void:
	var walls := StaticBody2D.new()
	var a := WALK_AREA
	walls.add_child(_box_shape(Rect2(a.position.x - 50, a.position.y - 50, a.size.x + 100, 50)))
	walls.add_child(_box_shape(Rect2(a.position.x - 50, a.end.y, a.size.x + 100, 50)))
	walls.add_child(_box_shape(Rect2(a.position.x - 50, a.position.y - 50, 50, a.size.y + 100)))
	walls.add_child(_box_shape(Rect2(a.end.x, a.position.y - 50, 50, a.size.y + 100)))
	add_child(walls)


func _box_shape(rect: Rect2) -> CollisionShape2D:
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = rect.size
	shape.position = rect.get_center()
	return shape
