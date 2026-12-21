class_name Gym
extends Node2D
## The gym floor: puts the equipment in place, lets members in, tells them where
## to go next, and handles coins, dumbbells and happiness.

signal help_offered(problem: Quirk)

const HELP_DISTANCE := 48.0
const WALK_AREA := Rect2(14, 160, 422, 560)
const MEMBER_AREA := Rect2(20, 150, 410, 650)  # members also use the doorway below
const PICKUP_DISTANCE := 26.0
const RACK_SPOT := Vector2(225, 200)
const HAPPINESS_SPEED := 2.0  # points per second
const DUMBBELL_SPOTS := [
	Vector2(222, 300), Vector2(90, 360), Vector2(250, 480), Vector2(170, 620),
	Vector2(390, 340), Vector2(330, 520), Vector2(60, 520), Vector2(300, 250),
]

var player := Player.new()
var dumbbells: Array[Node2D] = []
var members: Array[Member] = []
var stations: Array[Station] = []

var _room := RoomArt.new()
var _people := Node2D.new()  # sorted so whoever is lower on screen is in front
var _paths := PathFinder.new(MEMBER_AREA)
var _pictures := {}  # equipment id -> its sprite
var _origins := {}  # how far each picture sticks out past its corner
var _new_regulars: Array[MemberData] = []
var _next_visitor := 1.0
var _extra_visitors := 0  # people coming because of a viral video
var _problem: Quirk  # only one member problem at a time, so it never gets stressful
var _calm_left := 0.0  # seconds until the next problem is allowed


func _ready() -> void:
	add_to_group("debug_info")
	_origins = JSON.parse_string(FileAccess.get_file_as_string("res://assets/equipment/origins.json"))
	add_child(_room)
	_people.y_sort_enabled = true
	add_child(_people)
	_add_walls()
	for item in GameState.equipment:
		if GameState.is_open(item):
			_place(item)
	_update_locked_boxes()

	player.position = Vector2(225, 340)
	_people.add_child(player)
	if GameState.gym_level == 1:
		_new_regulars = _regulars_arriving_at(1)
	for i in GameState.balance.starting_dumbbells:
		spawn_dumbbell()

	GameState.leveled_up.connect(_on_level_up)
	GameState.upgraded.connect(_on_upgraded)
	GameState.boost_started.connect(func(supplement: SupplementData) -> void:
		PopText.show_at(self, player.position + Vector2(0, -100), supplement.cheer, Palette.LIME, 20, 0.6))


func _physics_process(delta: float) -> void:
	_handle_dumbbells()
	_let_visitors_in(delta)
	_check_problem(delta)
	_update_happiness(delta)


# ---------- Members ----------

func waiting_count() -> int:
	return stations.reduce(func(total: int, station: Station) -> int: return total + station.queue.size(), 0)


## Members inside, not counting people already on their way out.
func members_inside() -> int:
	return members.filter(func(member: Member) -> bool: return not member.going_home).size()


func let_in(who: MemberData) -> Member:
	var member := Member.create(who, _pick_look(who), _paths)
	members.append(member)
	_new_regulars.erase(who)  # never let the same regular in twice
	member.finished.connect(_on_member_finished.bind(member))
	member.gave_up.connect(_on_member_gave_up.bind(member))
	member.went_home.connect(func() -> void: members.erase(member))
	if who.quirk:
		member.quirk = who.quirk.new()
		member.quirk.member = member
		member.quirk.gym = self
		member.add_child(member.quirk)
	_people.add_child(member)
	_station_of_kind(EquipmentData.Kind.CHECK_IN).join(member)
	return member


func _let_visitors_in(delta: float) -> void:
	_next_visitor -= delta
	if _next_visitor > 0.0 or members_inside() >= GameState.capacity():
		return
	_next_visitor = GameState.seconds_between_visitors() * randf_range(0.7, 1.3)
	if _extra_visitors > 0:
		_extra_visitors -= 1
		_next_visitor = 1.0
	let_in(_pick_visitor())


func _pick_visitor() -> MemberData:
	if _new_regulars:
		return _new_regulars.pop_front()  # someone new always comes first
	var regulars := GameState.regulars.filter(func(person: MemberData) -> bool:
		return person.arrives_at_level <= GameState.gym_level and members.all(func(m: Member) -> bool: return m.data != person))
	if regulars and randf() < GameState.balance.regular_chance:
		return regulars.pick_random()
	return GameState.walk_in


# Avoids twins: looks nobody inside is wearing come first.
func _pick_look(who: MemberData) -> String:
	var unused := Array(who.looks).filter(func(look: String) -> bool:
		return members.all(func(m: Member) -> bool: return m.look != look))
	return (unused if unused else Array(who.looks)).pick_random()


func _on_member_finished(station: Station, member: Member) -> void:
	var item := station.item
	if item.pay:
		drop_coins(GameState.pay_for(item, member.data.pay_bonus), member.position)
	if item.kind == EquipmentData.Kind.WORKOUT:
		member.workouts_left -= 1
		if item.id == "rack" and randf() < GameState.value_of("rack"):
			spawn_dumbbell()
	_send_somewhere(member, item)


func _send_somewhere(member: Member, just_used: EquipmentData) -> void:
	if just_used.kind == EquipmentData.Kind.WORKOUT and randf() < GameState.balance.drink_chance:
		var cooler := _station_of_kind(EquipmentData.Kind.DRINK)
		if cooler.has_free_spot():
			cooler.join(member)
			return
	var next := _pick_workout(member, just_used) if member.workouts_left > 0 else null
	if next:
		next.join(member)
	else:
		member.go_home()


# Picks at random, but favourites and machines without a queue are more likely.
func _pick_workout(member: Member, just_used: EquipmentData) -> Station:
	var choices: Array[Station] = []
	var weights := PackedFloat32Array()
	for station in stations:
		if station.item.kind != EquipmentData.Kind.WORKOUT or station.item == just_used:
			continue
		if station.queue.size() >= GameState.balance.longest_queue:
			continue
		var weight := 1.0 / (1.0 + station.queue.size()) if not station.has_free_spot() else 2.0
		if _problem and _problem.station == station:
			weight *= GameState.balance.hog_popularity
		if station.item.id == member.data.favourite:
			weight *= GameState.balance.favourite_weight
		choices.append(station)
		weights.append(weight)
	return choices[RandomNumberGenerator.new().rand_weighted(weights)] if choices else null


func _on_member_gave_up(member: Member) -> void:
	GameState.happiness = maxf(0.0, GameState.happiness - GameState.balance.walk_out_unhappiness)
	PopText.show_at(self, member.position + Vector2(0, -90), "Too slow!", Palette.RED, 16, 0.6)


func _update_happiness(delta: float) -> void:
	var balance := GameState.balance
	var goal := balance.starting_happiness + GameState.value_of("cooler")
	goal -= dumbbells.size() * balance.dumbbell_unhappiness + waiting_count() * balance.queue_unhappiness
	if _problem:
		goal -= _problem.station.queue.size() * balance.hog_queue_unhappiness
	GameState.happiness = move_toward(GameState.happiness, clampf(goal, 0.0, 100.0), HAPPINESS_SPEED * delta)


func _station_of_kind(kind: EquipmentData.Kind) -> Station:
	for station in stations:
		if station.item.kind == kind:
			return station
	return null


func _regulars_arriving_at(level: int) -> Array[MemberData]:
	return GameState.regulars.filter(func(person: MemberData) -> bool: return person.arrives_at_level == level)


# ---------- Member problems (the "!" bubbles) ----------

func can_start_problem() -> bool:
	return _problem == null and _calm_left <= 0.0


func start_problem(problem: Quirk) -> void:
	_problem = problem


func end_problem() -> void:
	_problem = null
	_calm_left = GameState.balance.seconds_between_problems


## A happy member can bring friends: they arrive one after another.
func invite_visitors(count: int) -> void:
	_extra_visitors += count
	_next_visitor = minf(_next_visitor, 2.0)


func _check_problem(delta: float) -> void:
	if _problem == null:
		_calm_left -= delta
	elif _problem.wants_help() and player.position.distance_to(_problem.member.position) < HELP_DISTANCE:
		help_offered.emit(_problem)


## TESTING CHEAT: puts Bianca on the hip-thrust machine straight away.
func make_bianca_hog() -> void:
	var machine: Station
	for station in stations:
		if station.item.id == "hipthrust":
			machine = station
	if machine == null:
		PopText.show_at(self, player.position + Vector2(0, -100), "Needs gym level 6", Palette.YELLOW, 18, 1.0)
		return
	if _problem:
		return
	_calm_left = 0.0
	var bianca: Member
	for member in members.duplicate():
		if member.data.id == "bianca" and not member.going_home:
			bianca = member
		elif member.station == machine:
			member.go_home()
	if bianca == null:
		bianca = let_in(GameState.regulars.filter(func(person: MemberData) -> bool: return person.id == "bianca")[0])
	if bianca.station:
		bianca.station.leave(bianca)
	bianca.quirk.always = true
	bianca.position = machine.item.spots[0]
	machine.join(bianca)


# ---------- Coins and dumbbells ----------

func spawn_coin(value: int, from: Vector2) -> void:
	var on_floor := get_tree().get_nodes_in_group("coins").filter(func(coin: Coin) -> bool: return not coin.is_queued_for_deletion())
	if on_floor.size() >= GameState.balance.max_coins_on_floor:
		on_floor.pick_random().add_value(value)
		return
	var landing := from + Vector2.from_angle(randf_range(0.0, PI)) * randf_range(18.0, 40.0)
	landing = landing.clamp(WALK_AREA.position + Vector2(10, 10), WALK_AREA.end - Vector2(10, 10))
	_people.add_child(Coin.create(value, from, landing, player))


# Shares the money between a few coins, so there's always something to pick up.
func drop_coins(amount: int, where: Vector2) -> void:
	var count := mini(GameState.balance.coins_per_workout, amount)
	for i in count:
		spawn_coin(amount / count + (1 if i < amount % count else 0), where)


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


func _handle_dumbbells() -> void:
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


## Extra facts the feedback button attaches to each report.
func debug_info() -> Dictionary:
	return {
		"Player position": "%d, %d" % [player.position.x, player.position.y],
		"Dumbbells carried / on floor": "%d / %d" % [player.carried, dumbbells.size()],
		"Member problem": _problem.member.data.display_name if _problem else "none",
		"Members inside / waiting": "%d / %d" % [members_inside(), waiting_count()],
	}


# ---------- Equipment ----------

func _on_level_up(level: int) -> void:
	_new_regulars.append_array(_regulars_arriving_at(level))
	for item in GameState.equipment:
		if item.unlock_level == level:
			_place(item)
			Poof.dust(self, item.area)
			if item.solid.grow(12.0).has_point(player.position):  # don't trap the player inside
				player.position = Vector2(item.solid.get_center().x, item.solid.end.y + 16.0)
	_update_locked_boxes()
	for member in members:
		member.find_new_path()


func _on_upgraded(item: UpgradeData) -> void:
	if item is not EquipmentData:
		return
	_show_picture(item)
	Poof.dust(self, item.area)
	for station in stations:
		if station.item == item:
			station.update()  # it may have more room now


func _update_locked_boxes() -> void:
	_room.locked_equipment = GameState.equipment.filter(func(item: EquipmentData) -> bool: return not GameState.is_open(item))
	_room.queue_redraw()


func _place(item: EquipmentData) -> void:
	if item.kind != EquipmentData.Kind.DECOR:
		stations.append(Station.new(item))
	var sprite := Sprite2D.new()
	sprite.centered = false
	sprite.scale = Vector2.ONE * CharacterRig.ART_SCALE
	_pictures[item.id] = sprite
	if item.is_flat:
		add_child(sprite)
		move_child(sprite, 1)  # just above the floor, below everyone's feet
	else:
		# Sort by the bottom edge, so you walk behind it from above and in front from below.
		var body := StaticBody2D.new()
		body.position = Vector2(item.area.position.x, item.solid.end.y)
		body.add_child(sprite)
		body.add_child(_box_shape(Rect2(item.solid.position - body.position, item.solid.size)))
		_people.add_child(body)
		_paths.block(item.solid)
	_show_picture(item)


# Each upgrade level has its own picture.
func _show_picture(item: EquipmentData) -> void:
	var level := GameState.level_of(item)
	var origin: Array = _origins["%s_%d" % [item.id, level]]
	var sprite: Sprite2D = _pictures[item.id]
	sprite.texture = item.picture(level)
	sprite.position = item.area.position + Vector2(origin[0], origin[1])
	if not item.is_flat:
		sprite.position -= sprite.get_parent().position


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
