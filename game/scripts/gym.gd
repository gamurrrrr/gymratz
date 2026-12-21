class_name Gym
extends Node2D
## The gym floor: puts the equipment in place, lets members in, tells them where
## to go next, and handles coins, dumbbells and happiness.
## Everything here happens on a flat floor plan. GymView draws it from the diagonal angle.

signal help_offered(problem: Quirk)

const HELP_DISTANCE := 48.0
const CHAT_DISTANCE := 130.0
const WALK_AREA := Rect2(14, 160, 422, 560)
const MEMBER_AREA := Rect2(20, 150, 410, 650)  # members also use the doorway below
const PICKUP_DISTANCE := 26.0
const RACK_SPOT := Vector2(225, 200)
const HAPPINESS_SPEED := 2.0  # points per second
const DUMBBELL_SPOTS := [
	Vector2(222, 300), Vector2(90, 360), Vector2(250, 480), Vector2(170, 620),
	Vector2(390, 340), Vector2(330, 520), Vector2(60, 520), Vector2(300, 250),
]

var view := GymView.new()
var player := Player.new()
var dumbbells: Array[Node2D] = []
var members: Array[Member] = []
var stations: Array[Station] = []
var chores: Array[Chore] = []

var _paths := PathFinder.new(MEMBER_AREA)
var _new_regulars: Array[MemberData] = []
var _next_visitor := 1.0
var _extra_visitors := 0  # people coming because of a viral video
var _problem: Quirk  # only one member problem at a time, so it never gets stressful
var _drinks_left := 0
var _kind_words_in := 10.0  # seconds until a regular says something nice
var _squeak: Squeak
var _calm_left := 0.0  # seconds until the next problem is allowed


func _ready() -> void:
	add_to_group("debug_info")
	add_child(view)
	_add_walls()
	for item in GameState.equipment:
		if GameState.is_open(item):
			_place(item)
	_update_locked_boxes()
	_let_squeak_in()

	player.position = Vector2(225, 340)
	player.view.follow(player)
	view.add_player(player)
	add_child(player)
	if GameState.gym_level == 1:
		_new_regulars = _regulars_arriving_at(1)
	for i in GameState.balance.starting_dumbbells:
		spawn_dumbbell()

	_drinks_left = GameState.balance.drinks_per_refill[0]
	GameState.leveled_up.connect(_on_level_up)
	GameState.upgraded.connect(_on_upgraded)
	GameState.closer_friends.connect(func(person: MemberData, present: int) -> void:
		view.shout(player.position, 140, "%s likes you more! +%d gems" % [person.display_name, present], Palette.HOT_PINK, 18, 1.5))
	GameState.boost_started.connect(func(supplement: SupplementData) -> void:
		view.shout(player.position, 112, supplement.cheer, Palette.LIME, 20, 0.6))


func _physics_process(delta: float) -> void:
	_handle_dumbbells()
	_let_visitors_in(delta)
	_check_problem(delta)
	_do_chores(delta)
	_say_kind_words(delta)
	_update_cleanliness(delta)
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
	member.stops_using.connect(_make_mess)
	member.finished.connect(_on_member_finished.bind(member))
	member.gave_up.connect(_on_member_gave_up.bind(member))
	member.went_home.connect(_on_member_left.bind(member))
	if who.quirk:
		member.quirk = who.quirk.new()
		member.quirk.member = member
		member.quirk.gym = self
		member.view.add_child(member.quirk)
	_bring_in(member, member.view)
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
	var looks := Array(GameState.looks_of(who))
	var unused := looks.filter(func(look: String) -> bool:
		return members.all(func(m: Member) -> bool: return m.look != look))
	return (unused if unused else looks).pick_random()


func _on_member_finished(station: Station, member: Member) -> void:
	var item := station.item
	if item.pay:
		drop_coins(GameState.pay_for(item, GameState.pay_bonus_of(member.data)), member.position)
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
		if station.is_blocked():
			weight *= 0.3
		if _problem and _problem.station == station:
			weight *= GameState.balance.hog_popularity
		if station.item.id == member.data.favourite:
			weight *= GameState.balance.favourite_weight
		choices.append(station)
		weights.append(weight)
	return choices[RandomNumberGenerator.new().rand_weighted(weights)] if choices else null


func _on_member_gave_up(member: Member) -> void:
	GameState.happiness = maxf(0.0, GameState.happiness - GameState.balance.walk_out_unhappiness)
	view.shout(member.position, 106, "Too slow!", Palette.RED, 16, 0.6)


# Mess drags it down slowly (slower with an Air Freshener). Cleaning brings it up fast.
func _update_cleanliness(delta: float) -> void:
	var goal := 100.0 - dumbbells.size() * GameState.balance.dumbbell_dirt
	for chore in chores:
		goal -= chore.data.dirt
	var speed := 10.0 if goal > GameState.cleanliness else 2.0 * GameState.value_of("freshener")
	GameState.cleanliness = move_toward(GameState.cleanliness, maxf(goal, 0.0), speed * delta)


func _update_happiness(delta: float) -> void:
	var balance := GameState.balance
	var goal := balance.starting_happiness + GameState.value_of("cooler")
	goal -= waiting_count() * balance.queue_unhappiness
	goal -= (100.0 - GameState.cleanliness) / 100.0 * balance.dirty_unhappiness
	for chore in chores:
		goal -= chore.data.unhappiness
	if _problem:
		goal -= _problem.station.queue.size() * balance.hog_queue_unhappiness
	goal = clampf(goal, 0.0, 100.0)
	var speed := HAPPINESS_SPEED
	if goal < GameState.happiness:
		speed /= GameState.boost(SupplementData.Effect.FRESH)
	GameState.happiness = move_toward(GameState.happiness, goal, speed * delta)


## The machine with this id, or null if it isn't here yet.
func find_station(id: String) -> Station:
	for station in stations:
		if station.item.id == id:
			return station
	return null


func _station_of_kind(kind: EquipmentData.Kind) -> Station:
	for station in stations:
		if station.item.kind == kind:
			return station
	return null


func _let_squeak_in() -> void:
	if _squeak == null and GameState.gym_level >= GameState.balance.squeak_from_level:
		_squeak = Squeak.new()
		_squeak.gym = self
		_squeak.paths = _paths
		_squeak.position = Squeak.DROP_OFF
		_bring_in(_squeak, _squeak.view)


func _regulars_arriving_at(level: int) -> Array[MemberData]:
	return GameState.regulars.filter(func(person: MemberData) -> bool: return person.arrives_at_level == level)


# Regulars have a kind side: they cheer up a member who is close to them.
func _say_kind_words(delta: float) -> void:
	_kind_words_in -= delta
	if _kind_words_in > 0.0:
		return
	_kind_words_in = GameState.balance.seconds_between_kind_words * randf_range(0.7, 1.3)
	var here := members.filter(func(member: Member) -> bool: return not member.going_home)
	var talkers := here.filter(func(member: Member) -> bool: return not member.data.kind_words.is_empty())
	talkers.shuffle()
	for talker: Member in talkers:
		for friend: Member in here:
			if friend != talker and talker.position.distance_to(friend.position) < CHAT_DISTANCE:
				PopText.show_at(talker.view, Vector2(0, -128), Array(talker.data.kind_words).pick_random(), Palette.SKY, 14, 1.5)
				PopText.show_at(friend.view, Vector2(0, -106), "Thanks!", Palette.LIME, 13, 1.0)
				friend.cheer_up_quietly()
				GameState.happiness = minf(100.0, GameState.happiness + GameState.balance.kind_words_happiness)
				return


# ---------- Member problems (the "!" bubbles) ----------

func can_start_problem() -> bool:
	return _problem == null and _calm_left <= 0.0


func start_problem(problem: Quirk) -> void:
	Sound.play("alert")
	_problem = problem


func end_problem() -> void:
	_problem = null
	_calm_left = GameState.balance.seconds_between_problems


## Where on the picture someone needs help, or null when all is well.
func problem_spot() -> Variant:
	return _problem.member.view.position - Vector2(0, 50) if _problem and _problem.wants_help() else null


## A happy member can bring friends: they arrive one after another.
func invite_visitors(count: int) -> void:
	_extra_visitors += count
	_next_visitor = minf(_next_visitor, 2.0)


## A bad post: nobody new comes for a while.
func scare_visitors(seconds: float) -> void:
	_next_visitor += seconds / 2


## Sends someone to another machine in the middle of their workout.
func move_elsewhere(member: Member) -> void:
	var from := member.station
	from.leave(member)
	var next := _pick_workout(member, from.item)
	if next:
		next.join(member)
	else:
		member.go_home()


func _check_problem(delta: float) -> void:
	if _problem == null:
		_calm_left -= delta
	elif _problem.wants_help() and player.position.distance_to(_problem.member.position) < HELP_DISTANCE:
		help_offered.emit(_problem)


## TESTING CHEAT: a bit of everything to clean and fix.
func make_a_mess() -> void:
	for station in stations:
		if station.item.id == "bench":
			add_chore("sweat", station.item.spots[0], station)
		elif station.item.id == "treadmill":
			add_chore("broken", station.item.spots[0], station)
		elif station.item.id == "cooler":
			add_chore("cooler", station.item.spots[0], station)
	add_chore("litter", DUMBBELL_SPOTS[2])


## TESTING CHEAT: puts a regular on their favourite machine, so their problem starts.
func stage_problem(who: String) -> void:
	var person: MemberData = GameState.regulars.filter(func(p: MemberData) -> bool: return p.id == who)[0]
	var machine := find_station(person.favourite)
	if machine == null or _problem:
		view.shout(player.position, 112, "Needs a higher gym level" if machine == null else "One problem at a time", Palette.YELLOW, 18, 1.0)
		return
	_calm_left = 0.0
	var star: Member
	for member in members.duplicate():
		if member.data == person and not member.going_home:
			star = member
		elif member.station == machine:
			member.go_home()
	if machine.chore:
		machine.chore.remove()
	if who == "dot":  # Nana needs someone to stare at
		_put_at(let_in(GameState.walk_in), machine, machine.item.spots[0])
	if star == null:
		star = let_in(person)
	star.quirk.always = true
	_put_at(star, machine, machine.item.queue_start if who == "dot" else machine.item.spots[0])


func _put_at(member: Member, machine: Station, where: Vector2) -> void:
	if member.station:
		member.station.leave(member)
	member.position = where
	machine.join(member)


# ---------- Chores: cleaning, repairs and small favours ----------

## Puts a job on the floor, or at a machine. Gives back null if it can't be there now.
func add_chore(id: String, where: Vector2, station: Station = null) -> Chore:
	var data: ChoreData = GameState.chores[id]
	if GameState.gym_level < data.from_gym_level or chores.size() >= GameState.balance.most_chores or (station and station.chore):
		return null
	var chore := Chore.create(data, where)
	chores.append(chore)
	if station:
		station.chore = chore
	chore.finished.connect(_on_chore_finished.bind(chore))
	chore.gone.connect(func() -> void:
		chores.erase(chore)
		if station:
			station.chore = null
			station.update())
	_bring_in(chore, chore.view)
	return chore


func _do_chores(delta: float) -> void:
	for chore in chores.duplicate():
		chore.work(delta * GameState.value_of("mop"), player.position.distance_to(chore.position) < HELP_DISTANCE)


func _on_chore_finished(chore: Chore) -> void:
	Sound.play("done")
	GameState.count_for_tasks("chore")
	view.shout(chore.position, 100, chore.data.done_text, Palette.LIME, 16, 0.4)
	drop_coins(chore.data.reward * GameState.gym_level, chore.position)


func _make_mess(station: Station) -> void:
	var item := station.item
	var balance := GameState.balance
	var front := item.spots[0]
	if item.kind == EquipmentData.Kind.DRINK:
		if GameState.boost(SupplementData.Effect.FRESH) <= 1.0:
			_drinks_left -= 1
		if _drinks_left <= 0:
			_drinks_left = balance.drinks_per_refill[station.level() - 1]
			add_chore("cooler", front, station)
	elif item.kind == EquipmentData.Kind.WORKOUT:
		if randf() < balance.break_chance[station.level() - 1] and item.id in ["treadmill", "cable"]:
			add_chore("broken", front, station)
		elif randf() < balance.sweat_chance and item.id != "mirror":
			add_chore("sweat", front, station)
		elif randf() < balance.chalk_chance and item.id in ["squat", "platform"]:
			add_chore("chalk", front + Vector2(randf_range(-30, 30), 14))


func _on_member_left(member: Member) -> void:
	members.erase(member)
	if randf() < GameState.balance.litter_chance:
		var spot: Vector2 = DUMBBELL_SPOTS.pick_random() + Vector2(randf_range(-12, 12), 14)
		if not _paths.is_blocked(spot) and spot.distance_to(player.position) > 60.0:
			add_chore("litter", spot)


# ---------- Coins and dumbbells ----------

func spawn_coin(value: int, from: Vector2) -> void:
	var on_floor := get_tree().get_nodes_in_group("coins").filter(func(coin: Coin) -> bool: return not coin.is_queued_for_deletion())
	if on_floor.size() >= GameState.balance.max_coins_on_floor:
		on_floor.pick_random().add_value(value)
		return
	var landing := from + Vector2.from_angle(randf_range(0.0, PI)) * randf_range(18.0, 40.0)
	landing = landing.clamp(WALK_AREA.position + Vector2(10, 10), WALK_AREA.end - Vector2(10, 10))
	var coin := Coin.create(value, from, landing, player)
	_bring_in(coin, coin.view)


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
	var dumbbell := Node2D.new()
	dumbbell.position = free_spots.pick_random()
	_bring_in(dumbbell, view.new_dumbbell())
	dumbbells.append(dumbbell)


func _handle_dumbbells() -> void:
	for dumbbell in dumbbells.duplicate():
		if player.can_carry_more() and dumbbell.position.distance_to(player.position) < PICKUP_DISTANCE:
			player.carried += 1
			Sound.play("pick_up")
			dumbbells.erase(dumbbell)
			dumbbell.queue_free()
			view.shout(player.position, 122, "Got it!", Palette.LIME, 14)
	if player.carried > 0 and player.position.distance_to(RACK_SPOT) < 48.0:
		var returned := player.carried
		player.carried = 0
		Sound.play("rack")
		view.shout(RACK_SPOT, 60, "Racked!", Palette.GREEN)
		GameState.dumbbells_returned(returned)


## Extra facts the feedback button attaches to each report.
func debug_info() -> Dictionary:
	return {
		"Player position": "%d, %d" % [player.position.x, player.position.y],
		"Dumbbells carried / on floor": "%d / %d" % [player.carried, dumbbells.size()],
		"Chores": ", ".join(chores.map(func(chore: Chore) -> String: return chore.data.id)),
		"Cleanliness": "%d%%" % roundi(GameState.cleanliness),
		"Member problem": _problem.member.data.display_name if _problem else "none",
		"Members inside / waiting": "%d / %d" % [members_inside(), waiting_count()],
	}


# ---------- Equipment ----------

func _on_level_up(level: int) -> void:
	_new_regulars.append_array(_regulars_arriving_at(level))
	if GameState.is_top_level():  # the Grand Re-Opening: all the regulars come to celebrate
		_new_regulars = GameState.regulars.filter(func(person: MemberData) -> bool: return members.all(func(m: Member) -> bool: return m.data != person))
		invite_visitors(_new_regulars.size())
	for item in GameState.equipment:
		if item.unlock_level == level:
			_place(item)
			view.dust(item.area)
			if item.starts_broken:
				add_chore("broken", item.spots[0], stations.back())
			if item.solid.grow(12.0).has_point(player.position):  # don't trap the player inside
				player.position = Vector2(item.solid.get_center().x, item.solid.end.y + 16.0)
	_update_locked_boxes()
	_let_squeak_in()
	for member in members:
		member.find_new_path()


func _on_upgraded(item: UpgradeData) -> void:
	if item is not EquipmentData:
		return
	view.show_machine(item, GameState.level_of(item))
	view.dust(item.area)
	for station in stations:
		if station.item == item:
			station.update()  # it may have more room now


func _update_locked_boxes() -> void:
	view.show_locked(GameState.equipment.filter(func(item: EquipmentData) -> bool: return not GameState.is_open(item)))


func _place(item: EquipmentData) -> void:
	if item.kind != EquipmentData.Kind.DECOR:
		stations.append(Station.new(item))
	if item.solid.size != Vector2.ZERO:
		var body := StaticBody2D.new()
		body.add_child(_box_shape(item.solid))
		add_child(body)
		_paths.block(item.solid)
	view.show_machine(item, GameState.level_of(item))


# Puts someone (or something) on the floor plan, and their picture in the room.
func _bring_in(actor: Node2D, picture: Standee) -> void:
	picture.follow(actor)
	if picture.get_parent() == null:
		view.add(picture)
	add_child(actor)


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
