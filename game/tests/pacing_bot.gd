extends SceneTree
## A robot player for checking prices: it walks to coins, tidies dumbbells, buys the
## cheapest upgrade it can, and prints how many minutes each gym level took.
## Run:  godot --headless --fixed-fps 60 --path game --script res://tests/pacing_bot.gd -- 60 1
## The numbers are how many game minutes to play, and which gym level to start at
## (with everything from earlier levels already bought). One hour takes about a minute.

var _state: Node
var _gym: Node2D
var _minutes := 0.0
var _spent := 0
var _helped := 0
var _last_position := Vector2.ZERO


func _initialize() -> void:
	var numbers := OS.get_cmdline_user_args()
	_play(float(numbers[0]) if numbers else 60.0, int(numbers[1]) if numbers.size() > 1 else 1)


func _play(minutes_to_play: float, start_level: int) -> void:
	_state = root.get_node("GameState")
	var saver := root.get_node("SaveGame")
	saver.path = "user://pacing_bot_save.json"
	saver.erase()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	_skip_to(start_level)
	saver._started = false  # no saving, so it runs faster
	_gym = get_nodes_in_group("debug_info")[0]
	var party: Control = get_nodes_in_group("pausing_menus")[2]
	var minigames: Array = get_nodes_in_group("pausing_menus").slice(3, 6)
	var report := {}
	_state.leveled_up.connect(func(level: int) -> void: print("%6.1f min  gym level %d" % [_minutes, level]))
	_state.upgraded.connect(func(item: Resource) -> void:
		print("%6.1f min  bought %s %d" % [_minutes, item.id, _state.level_of(item)]))

	var frame := 0
	while _minutes < minutes_to_play:
		await physics_frame
		frame += 1
		_minutes = frame / 3600.0
		while party.visible:
			party._next()
		for game: Control in minigames:
			if game.visible and not game._over:  # win 7 times out of 10
				_helped += 1
				game._close(randf() < 0.7)
		if frame % 6 == 0:
			_steer()
		if frame % 60 == 0:
			_shop()
			for key: String in ["waiting", "inside", "happiness", "clean", "chores", "floor coins"]:
				report[key] = report.get(key, 0.0) + {"waiting": _gym.waiting_count(), "inside": _gym.members_inside(),
					"happiness": _state.happiness, "clean": _state.cleanliness, "chores": _gym.chores.size(), "floor coins": get_nodes_in_group("coins").size()}[key]
		if frame % 36000 == 0:
			print("%6.1f min  coins %d, spent %d, problems solved %d  averages: %s" % [_minutes, _state.coins, _spent, _helped, report.keys().map(func(k: String) -> String: return "%s %.1f" % [k, report[k] / 600.0])])
			report = {}
	quit()


func _shop() -> void:
	var choices: Array = _state.all_upgrades().filter(_state.can_buy)
	choices.sort_custom(func(a: Resource, b: Resource) -> bool: return _state.cost_of(a) < _state.cost_of(b))
	if choices:
		_spent += _state.cost_of(choices[0])
		_state.buy(choices[0])


func _skip_to(level: int) -> void:
	while _state.gym_level < level:
		for item: Resource in _state.all_upgrades():
			while not _state.is_maxed(item) and _state.level_needed_for(item) <= _state.gym_level:
				_state.owned[item.id] = _state.level_of(item) + 1
		_state.add_xp(_state.xp_needed() - _state.gym_xp)


func _steer() -> void:
	var player: Node2D = _gym.player
	var targets: Array = get_nodes_in_group("coins").map(func(coin: Node2D) -> Vector2: return coin.position)
	if player.can_carry_more():
		targets.append_array(_gym.dumbbells.map(func(d: Node2D) -> Vector2: return d.position))
	if player.carried >= 2 or (player.carried > 0 and _gym.dumbbells.is_empty()):
		targets = [_gym.RACK_SPOT + Vector2(0, 12)]
	for chore: Node2D in _gym.chores:
		if player.position.distance_to(chore.position) < 42.0:  # stay here until the job is done
			player.joystick.direction = Vector2.ZERO
			return
		targets.append(chore.position)
	if _gym._problem and _gym._problem.wants_help():
		targets = [_gym._problem.member.position]
	if targets.is_empty():
		player.joystick.direction = Vector2.ZERO
		return
	targets.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.distance_squared_to(player.position) < b.distance_squared_to(player.position))
	var path: PackedVector2Array = _gym._paths.find(player.position, _walkable_near(targets[0]))
	_walk(player.position.direction_to(path[0]))
	if player.position.distance_to(_last_position) < 0.5:  # bumped into something, so step aside
		_walk(Vector2.from_angle(randf() * TAU))
	_last_position = player.position


# The stick works in screen directions, so turn floor plan directions into those.
func _walk(direction: Vector2) -> void:
	_gym.player.joystick.direction = Iso.to_screen(direction).normalized()


# Coins can land against equipment. Standing beside them is close enough to grab them.
func _walkable_near(target: Vector2) -> Vector2:
	for distance in range(0, 70, 10):
		for i in 12:
			var spot: Vector2 = target + Vector2.from_angle(TAU * i / 12.0) * distance
			if _gym.WALK_AREA.has_point(spot) and not _gym._paths.is_blocked(spot):
				return spot
	return target
