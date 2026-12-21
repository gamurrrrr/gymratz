extends SceneTree
## A robot that plays the game for a few seconds and checks the basics work.
## Run:  godot --headless --path game --script res://tests/smoke_test.gd

var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var state := root.get_node("GameState")
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	var gym: Node2D = get_nodes_in_group("debug_info")[0]
	var player: Node2D = gym.player

	# Walking, and being stopped by solid equipment
	var start: Vector2 = player.position
	player.joystick.direction = Vector2.UP
	await _frames(20)
	_check(player.position.y < start.y - 20, "the joystick moves the player")
	player.position = Vector2(100, 340)
	await _frames(90)
	_check(player.position.y > 304, "the bench blocks the player")
	player.joystick.direction = Vector2.ZERO

	# Coins
	player.position = Vector2(225, 420)
	gym.spawn_coin(10, player.position)
	await _frames(90)
	_check(state.coins == 10, "walking near a coin collects it")

	# Dumbbells: pick up two (the limit), rack them, then one more to finish the task
	for i in 3:
		gym.spawn_dumbbell()
	_check(gym.dumbbells.size() == 3, "no more than 3 dumbbells on the floor")
	for dumbbell: Node2D in gym.dumbbells.duplicate():
		player.position = dumbbell.position
		await _frames(3)
	_check(player.carried == 2, "you can carry 2 dumbbells at most")
	player.position = gym.RACK_SPOT
	await _frames(3)
	_check(player.carried == 0 and state.task_progress == 2, "the rack takes the dumbbells")
	player.position = gym.dumbbells[0].position
	await _frames(3)
	player.position = gym.RACK_SPOT
	await _frames(3)
	_check(state.coins >= 60 and state.task_progress == 0, "finishing the task pays the reward")

	# Feedback box
	# (Loaded here, not named at the top, because the autoloads must exist first.)
	var sender: GDScript = load("res://scripts/debug/report_sender.gd")
	var feedback: CanvasLayer = main.get_children().back()
	print("a log line to find later")
	feedback.open()
	for i in 5:
		await process_frame
	_check(paused, "opening the feedback box pauses the game")
	feedback._note.text = "The bench is too shiny"
	var report: String = feedback.build_report()
	for expected in ["The bench is too shiny", "**Bug**", "Player position", "Coins / gems", "a log line to find later"]:
		_check(report.contains(expected), "the report includes '%s'" % expected)
	var url: String = sender.issue_url("Bug: & test", "x y\n".repeat(5000))
	_check(url.length() <= sender.MAX_URL_LENGTH and url.contains("%26%20test"), "long reports still fit in a GitHub link")
	feedback.close()
	_check(not paused, "closing the box continues the game")

	print("SMOKE TEST %s" % ("PASSED" if _failures == 0 else "FAILED (%d problems)" % _failures))
	quit(1 if _failures else 0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(passed: bool, what: String) -> void:
	print("%s %s" % ["ok  " if passed else "FAIL", what])
	if not passed:
		_failures += 1
