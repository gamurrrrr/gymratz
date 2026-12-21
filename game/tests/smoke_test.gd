extends SceneTree
## A robot that plays the game for a few seconds and checks the basics work.
## Run:  godot --headless --path game --script res://tests/smoke_test.gd

var _failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	var state := root.get_node("GameState")
	var saver := root.get_node("SaveGame")
	saver.path = "user://smoke_test_save.json"  # never touch a real save
	root.get_node("Sound").path = "user://smoke_test_settings.cfg"
	saver.erase()
	var main: Node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	await physics_frame
	var gym: Node2D = get_nodes_in_group("debug_info")[0]
	var player: Node2D = gym.player
	gym._next_visitor = INF  # keep visitors out until we want them

	# Walking, and being stopped by solid equipment
	var start: Vector2 = player.position
	player.joystick.direction = Vector2.UP
	await _frames(20)
	var moved: Vector2 = Iso.to_screen(player.position) - Iso.to_screen(start)
	_check(moved.y < -10 and absf(moved.x) < 1.0, "pushing the joystick up moves the player straight up the screen")
	player.joystick.direction = Iso.to_screen(Vector2.UP).normalized()  # towards the back wall
	player.position = Vector2(100, 340)
	await _frames(90)
	_check(player.position.y > 304, "the bench blocks the player")
	player.joystick.direction = Vector2.ZERO

	_check(state.guide_step >= 1, "Squeak's guide moves on after you walk")

	# Coins
	player.position = Vector2(225, 420)
	state.coins = 0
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

	_check(state.guide_step >= 3, "the guide notices the dumbbell and the rack")
	await _test_members(state, gym)
	await _test_chores(state, gym)
	_test_upgrades(state, gym)
	_close_party_box()
	await _test_boosts(state)
	_test_levels(state, gym)
	gym._new_regulars.clear()  # no party guests yet, the next tests need a calm gym
	gym._extra_visitors = 0
	gym._next_visitor = INF
	await _test_squeak(state, gym)
	await _test_menus(main)
	await _test_bianca(state, gym, main)
	await _test_kai_and_nana(state, gym)
	await _test_bench_press(state)
	_test_sound()
	_test_today(state, saver)
	_test_looks(state, gym)
	await _test_guide(state, main)
	await _test_shake_and_gainer(state)
	_test_milo_and_chad(state, gym)
	_test_party_and_cookies(state, gym)
	_test_saving(state, saver)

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

	saver.erase()
	print("SMOKE TEST %s" % ("PASSED" if _failures == 0 else "FAILED (%d problems)" % _failures))
	quit(1 if _failures else 0)


func _test_members(state: Node, gym: Node2D) -> void:
	var visitors: Array = []
	for i in 4:
		visitors.append(gym.let_in(state.walk_in))
	var desk: RefCounted = visitors[0].station
	_check(desk.is_using(visitors[0]) and desk.queue.size() == 3, "one member checks in while the others queue")
	var bench: RefCounted = gym.stations.filter(func(s: RefCounted) -> bool: return s.item.id == "bench")[0]
	for visitor: Node2D in visitors.slice(0, 2):
		desk.leave(visitor)
		bench.join(visitor)
	_check(bench.queue == [visitors[1]], "the bench holds one person, and the next one waits")
	bench.leave(visitors[0])
	_check(bench.is_using(visitors[1]) and bench.queue.is_empty(), "when the bench is free, the next person gets it")
	visitors[0].go_home()

	# Fill the bench again, and let someone run out of patience
	if visitors[2].station:
		visitors[2].station.leave(visitors[2])
	bench.join(visitors[2])
	visitors[2].position = bench.item.queue_start
	await _frames(5)
	visitors[2]._patience = 0.001
	visitors[1]._time_left = 100.0
	var before: float = state.happiness
	await _frames(10)
	_check(visitors[2].going_home and state.happiness < before - 3.0, "someone who waits too long walks out unhappy")

	state.coins_on_floor = 0
	visitors[1].position = bench.item.spots[0]
	await _frames(5)
	visitors[1]._time_left = 0.0
	await _frames(5)
	_check(state.coins_on_floor >= bench.item.pay[0], "a finished workout drops coins")

	Engine.time_scale = 4.0
	await _frames(60 * 40)
	Engine.time_scale = 1.0
	_check(gym.members.is_empty(), "everybody goes home in the end")


func _test_chores(state: Node, gym: Node2D) -> void:
	state.balance.most_chores = 4
	state.gym_level = 6
	gym.player.position = Vector2(225, 700)
	var bench: RefCounted = gym.find_station("bench")
	var sweat: Node2D = gym.add_chore("sweat", bench.item.spots[0], bench)
	_check(not bench.has_free_spot(), "nobody can use a sweaty bench")
	_check(gym.add_chore("plates", bench.item.spots[0], bench) == null, "one job per machine at a time")
	await _frames(120)
	_check(state.cleanliness < 99.0, "mess makes the gym less clean")
	gym.player.position = sweat.position
	await _frames(120)
	_check(gym.chores.is_empty() and bench.has_free_spot(), "standing next to it cleans the bench")

	var milo_data: Resource = state.regulars.filter(func(person: Resource) -> bool: return person.id == "milo")[0]
	var milo: Node2D = gym.let_in(milo_data)
	milo.station.leave(milo)
	bench.join(milo)
	gym.player.position = Vector2(225, 700)
	state.balance.milo_help_chance[0] = 1.0
	milo.position = bench.item.spots[0]
	await _frames(5)
	_check(gym.chores.size() == 1 and gym.chores[0].data.id == "help", "Milo asks for help")
	gym.player.position = milo.position
	await _frames(150)
	_check(gym.chores.is_empty() and state.helps_for("milo") == 1, "helping Milo makes you better friends")
	milo.queue_free()
	bench.leave(milo)
	gym.members.clear()
	state.balance.sweat_chance = 0.0  # keep the rest of the test predictable
	state.balance.break_chance.fill(0.0)
	state.balance.most_chores = 0
	state.gym_level = 1
	state.gym_xp = 0
	state.scoops = {}


func _test_upgrades(state: Node, gym: Node2D) -> void:
	var bench: Resource = state.equipment.filter(func(item: Resource) -> bool: return item.id == "bench")[0]
	state.coins = bench.costs[0] - 1
	_check(not state.buy(bench), "you can't buy what you can't afford")
	state.coins = bench.costs[0] + 5
	var old_pay: int = state.pay_for(bench)
	_check(state.buy(bench) and state.coins == 5, "buying an upgrade spends the coins")
	_check(state.pay_for(bench) > old_pay, "an upgraded bench pays more")
	_check(gym.view._machines["bench"]._strips[0].texture == load("res://assets/gym/bench_2_tall1.png"), "an upgraded bench looks different")
	_check(state.gym_level == 2, "the first upgrade takes the gym to level 2")
	state.coins = 1_000_000
	_check(not state.buy(bench), "the next bench upgrade needs a higher gym level")


func _test_boosts(state: Node) -> void:
	var pre: Resource = _supplement(state, "pre_workout")
	var creatine: Resource = _supplement(state, "creatine")
	var rack: Resource = state.equipment.filter(func(item: Resource) -> bool: return item.id == "rack")[0]
	var speed: float = state.walk_speed()
	var pay: int = state.pay_for(rack)
	_check(not state.take_scoop(pre), "you can't take a scoop you don't have")
	state.scoops = {"pre_workout": 20, "creatine": 1}
	state.take_scoop(pre)
	state.take_scoop(creatine)
	_check(is_equal_approx(state.walk_speed(), speed * 1.5), "Pre-Workout makes you 50% faster")
	_check(state.pay_for(rack) == roundi(rack.pay[0] * 1.3), "Creatine adds 30% coins")
	for i in 15:
		state.take_scoop(pre)
	_check(state.boost_left(pre) <= state.balance.boost_time_limit and is_equal_approx(state.walk_speed(), speed * 1.5),
		"more scoops add time, not power, up to the limit")
	state.boosts = {"pre_workout": 0.05}
	await _frames(10)
	_check(is_equal_approx(state.walk_speed(), speed), "the boost ends when the time is up")
	_check(pay == state.pay_for(rack), "coins go back to normal too")


func _test_levels(state: Node, gym: Node2D) -> void:
	# Buying everything a level offers must always be enough to reach the next one,
	# or a player could get stuck.
	var xp_so_far := 0
	var xp_needed := 0
	for level in range(1, state.levels.last_level()):
		for item: Resource in state.all_upgrades():
			for step in item.costs.size():
				if item.needs_gym_level[step] == level:
					xp_so_far += item.xp[step]
		xp_needed += state.levels.xp_to_next[level - 1]
		_check(xp_so_far >= xp_needed, "upgrades alone can finish level %d (%d XP, needs %d)" % [level, xp_so_far, xp_needed])
	for item: Resource in state.all_upgrades():
		var steps: int = item.costs.size()
		var equipment: bool = "slots" in item
		_check(item.needs_gym_level.size() == steps and item.xp.size() == steps and item.perks.size() == steps
			and (item.values.is_empty() or item.values.size() == steps + 1)
			and (not equipment or (_has_pictures(item) and item.slots.size() == 4 and item.seconds.size() == 4 and item.pay.size() in [0, 4])),
			"%s has a number for every level" % item.id)

	while not state.is_top_level():
		state.add_xp(50)
	_check(gym.stations.size() == 10, "all 10 machines are open at the top level")
	_check(state.scoops_of(_supplement(state, "creatine")) > 0, "levelling up gives free scoops")
	for station: RefCounted in gym.stations:
		var places: Array = Array(station.item.spots)
		if station.item.queue_step != Vector2.ZERO:
			for i in state.balance.longest_queue:
				places.append(station.item.queue_start + station.item.queue_step * i)
		_check(places.all(func(place: Vector2) -> bool: return not gym._paths.is_blocked(place)), "members can stand everywhere at %s" % station.item.id)


func _test_squeak(state: Node, gym: Node2D) -> void:
	paused = false
	gym.player.position = Vector2(400, 700)
	await _frames(2)
	_check(gym._squeak != null, "Squeak has moved in")
	state.coins = 0
	state.coins_on_floor = 0
	for old: Node in get_nodes_in_group("coins"):
		old.free()
	await _frames(60 * 8)  # let him hand in what he already had
	state.coins = 0
	state.coins_on_floor = 0
	gym.spawn_coin(25, Vector2(225, 350))
	await _frames(60 * 14)
	_check(state.coins == 25 and state.coins_on_floor == 0, "Squeak collects coins and hands them in")
	paused = true


func _test_menus(main: Node) -> void:
	var menus := get_nodes_in_group("pausing_menus")
	_check(paused and menus[2].visible, "levelling up shows the party box and pauses the game")
	_close_party_box()
	_check(not paused, "closing the party box continues the game")
	main._hud.upgrades_pressed.emit()
	await process_frame
	_check(paused and menus[0].list.get_child_count() == root.get_node("GameState").all_upgrades().size() + 1, "the Upgrades menu lists everything")
	menus[0].close()
	main._hud.supps_pressed.emit()
	await process_frame
	_check(paused and menus[1].visible, "the Supps menu opens")
	menus[1].close()
	_check(not paused, "closing the menus continues the game")


func _test_bianca(state: Node, gym: Node2D, main: Node) -> void:
	var game: Control = get_nodes_in_group("pausing_menus")[3]
	gym.player.position = Vector2(225, 700)
	gym.stage_problem("bianca")
	await _frames(3)
	var bianca: Node2D = gym.members.filter(func(m: Node2D) -> bool: return m.data.id == "bianca")[0]
	var machine: RefCounted = bianca.station
	_check(bianca.quirk.wants_help() and gym._problem == bianca.quirk, "Bianca hogs the hip-thrust machine")
	var fan: Node2D = gym.let_in(state.walk_in)
	fan.station.leave(fan)
	machine.join(fan)
	_check(machine.queue == [fan], "people queue up behind her")

	gym.player.position = bianca.position + Vector2(30, 0)
	await _frames(3)
	_check(paused and game.visible, "walking up to her starts Wrap It Up")
	await _play_minigame(game, false)
	_check(not paused and not bianca.quirk.wants_help() and machine.is_using(bianca), "three blurry shots: she stays, and you wait to retry")
	gym.player.position = Vector2(225, 700)
	bianca.quirk._retry_left = 0.0
	await _frames(2)
	gym.player.position = bianca.position + Vector2(30, 0)
	await _frames(3)
	var money: int = state.coins_on_floor
	await _play_minigame(game, true)
	_check(bianca.going_home and state.coins_on_floor > money, "three good shots: she tips and leaves")
	_check(machine.is_using(fan) and gym._problem == null and not gym.can_start_problem(), "the queue moves on, then there's a calm break")
	for member: Node2D in gym.members:
		member.queue_free()
	gym.members.clear()


func _test_kai_and_nana(state: Node, gym: Node2D) -> void:
	var games := get_nodes_in_group("pausing_menus")
	gym.player.position = Vector2(225, 700)
	state.cleanliness = 100.0
	gym.stage_problem("kai")
	await _frames(3)
	var kai: Node2D = gym.members.filter(func(m: Node2D) -> bool: return m.data.id == "kai")[0]
	_check(kai.quirk.wants_help(), "Kai blocks the mirror")
	gym.player.position = kai.position + Vector2(20, 20)
	await _frames(3)
	_check(games[4].size == root.get_visible_rect().size, "minigames fill the screen")
	_check(games[4].visible, "walking up to him starts Photobomb")
	var crowd: int = gym._extra_visitors
	await _play_minigame(games[4], true)
	_check(kai.going_home and gym._extra_visitors > crowd, "he leaves, and his selfie of a clean gym brings a crowd")
	gym._extra_visitors = 0
	gym._next_visitor = INF

	for won: bool in [true, false]:
		gym.player.position = Vector2(225, 700)
		gym._calm_left = 0.0
		gym.stage_problem("dot")
		await _frames(5)
		var nana: Node2D = gym.members.filter(func(m: Node2D) -> bool: return m.data.id == "dot")[0]
		var platform: RefCounted = nana.station
		var victim: Node2D = platform.someone_using()
		_check(nana.quirk.wants_help() and victim != nana, "Nana stares at whoever has her spot")
		gym.player.position = nana.position + Vector2(20, 20)
		await _frames(3)
		await _play_minigame(games[5], won)
		_check(platform.is_using(nana) and victim.going_home != won, "Nana gets her spot, and the other person %s" % ("moves on happily" if won else "runs away"))
	for member: Node2D in gym.members:
		member.queue_free()
	gym.members.clear()


func _test_today(state: Node, saver: Node) -> void:
	state.today = "2000-01-01"
	state.login_claimed_on = "2000-01-01"
	state.login_day = 2
	state.task_counts = {"dumbbell": 99}
	var gems: int = state.gems
	_check(state.is_login_ready(), "a new day brings a login present")
	state.claim_login()
	state.claim_login()
	_check(state.gems == gems + 5 and state.login_day == 3, "you can open it once a day")
	_check(state.task_counts.is_empty(), "daily tasks start fresh")
	var tasks: Array = state.todays_tasks()
	_check(tasks.size() == 3 and tasks == state.todays_tasks(), "three daily tasks, the same all day")
	_check(not state.is_task_ready(tasks[0]), "a task isn't ready at the start")
	for task: Resource in tasks:
		state.count_for_tasks(task.id, task.goal)
		state.claim_task(task)
	gems = state.gems
	state.claim_task(tasks[0])
	state.claim_chest()
	state.claim_chest()
	_check(state.gems == gems + state.balance.chest_gems and state.presents_ready() == 0, "three tasks open the bonus chest, once")

	state.gym_level = 4
	_check(state.collect_away_coins(60) == 0, "a short break earns nothing")
	_check(state.collect_away_coins(3600) == 60 * 40, "an hour away earns coins")
	_check(state.collect_away_coins(1e9) == 120 * 40, "but only up to two hours")
	_check(not state.is_supplement_open(_supplement(state, "bcaas")), "BCAAs come later")
	state.gym_level = 10
	saver.save()
	saver.load_game()
	_check(saver.seconds_away < 5.0, "the save remembers when you left")


func _test_looks(state: Node, gym: Node2D) -> void:
	var by_id := {}
	for item: Resource in state.looks:
		by_id[item.id] = item
	for skin: Resource in state.looks.filter(func(i: Resource) -> bool: return i.kind == 0):
		for outfit: Resource in state.looks.filter(func(i: Resource) -> bool: return i.kind == 2):
			for part in ["body", "arm_l", "leg_r"]:
				if not ResourceLoader.exists("res://assets/wardrobe/%s/%s_%s.png" % [outfit.id, skin.id, part]):
					_check(false, "there is a picture of %s in %s" % [outfit.id, skin.id])
	state.friendship = {}
	state.wear(by_id["red_tank"])
	_check(state.look[2] == "rat_tee", "you can't wear what you don't have")
	state.friendship = {"chad": 25}
	state.wear(by_id["red_tank"])
	_check(state.look[2] == "red_tank" and gym.player._rig._parts["body"].texture.resource_path.contains("red_tank"), "Chad's best friend can wear his tank top")
	state.wear(by_id["plus"])
	_check(gym.player._rig._parts["body"].scale.x > gym.player._rig._parts["head"].scale.x, "a bigger body build looks bigger")
	state.coins = 1500
	state.buy_look(by_id["red_cap"])
	state.buy_look(by_id["red_cap"])
	_check(state.coins == 0 and state.look[1] == "red_cap", "buying a cap costs coins once, and you wear it")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(state.to_save()))
	state.reset()
	state.from_save(saved)
	_check(state.look == ["caramel", "red_cap", "red_tank", "plus"], "your look is saved")


func _test_shake_and_gainer(state: Node) -> void:
	var shake: Resource = _supplement(state, "protein_shake")
	var scoops: Dictionary = state.scoops
	state.scoops = {"protein_shake": 2, "mass_gainer": 1}
	state.boosts = {}
	state.take_scoop(shake)
	_check(not state.can_take(shake), "one Protein Shake at a time")
	await _frames(5)
	_check(state.boost_left(shake) == 3.0, "a Protein Shake lasts for tries, not for time")
	_check(state.finish_lift(40, true).strength == 12, "a Protein Shake gives 50% more strength")
	state.finish_lift(40, false)
	state.finish_lift(40, false)
	_check(state.finish_lift(40, true).strength == 8, "after 3 tries the shake is finished")
	state.gym_level = 5
	var normal: int = state.collect_away_coins(9e9)
	state.take_scoop(_supplement(state, "mass_gainer"))
	_check(state.collect_away_coins(9e9) == normal * 3 and state.collect_away_coins(9e9) == normal, "Mass Gainer works for one time away")
	state.scoops = scoops


func _test_milo_and_chad(state: Node, gym: Node2D) -> void:
	var milo: Resource = state.regulars.filter(func(p: Resource) -> bool: return p.id == "milo")[0]
	var seen := []
	var friends: Dictionary = state.friendship
	for step: Array in [[0, 1], [10, 1], [30, 7], [30, 8]]:
		state.friendship = {"milo": step[0]}
		state.gym_level = step[1]
		seen.append(state.looks_of(milo)[0])
	_check(seen == ["milo", "milo_regular", "milo_regular", "milo_legend"], "Milo grows up as you help him")
	state.friendship = friends
	var chad: Node2D = gym.let_in(state.regulars.filter(func(p: Resource) -> bool: return p.id == "chad")[0])
	var bench: RefCounted = gym.find_station("bench")
	state.owned["bench"] = 2
	chad.quirk.always = true
	state.happiness = 50.0
	chad.quirk.started_using(bench)
	chad.quirk.finished_using(bench)
	_check(state.happiness == 50.0 + state.balance.pr_day_happiness, "Chad's PR Day makes everyone happy")
	chad.station.leave(chad)
	gym.members.erase(chad)
	chad.queue_free()


func _test_party_and_cookies(state: Node, gym: Node2D) -> void:
	var party: Control = get_nodes_in_group("pausing_menus")[2]
	state.gym_level = 9
	state.gym_xp = 0
	state.add_xp(state.xp_needed())
	_check(party._title.text.begins_with("GRAND RE-OPENING") and gym._new_regulars.size() + gym.members.size() >= 6, "at the top level everyone comes to the party")
	_check(gym._squeak._picture.texture.resource_path.contains("gold"), "Squeak turns gold")
	_close_party_box()
	gym._new_regulars.clear()
	gym._extra_visitors = 0
	gym._next_visitor = INF
	var nana: Node2D = gym.let_in(state.regulars.filter(func(p: Resource) -> bool: return p.id == "dot")[0])
	state.balance.most_chores = 4
	state.balance.cookie_chance = 1.0
	nana.quirk.finished_using(gym.find_station("desk"))
	_check(gym.chores.back().data.id == "cookies", "Nana Dot brings cookies")
	gym.chores.back().remove()
	var friend: Node2D = gym.let_in(state.walk_in)
	friend._patience = 0.2
	state.happiness = 50.0
	gym._kind_words_in = 0.0
	gym._say_kind_words(0.1)
	_check(friend._patience == 1.0 and state.happiness > 50.0, "regulars cheer up the people near them")
	friend.station.leave(friend)
	gym.members.erase(friend)
	friend.queue_free()
	nana.station.leave(nana)
	gym.members.erase(nana)
	nana.queue_free()
	var sound := root.get_node("Sound")
	sound.use_pounds = true
	_check(load("res://scripts/ui.gd").weight(100) == "220 lbs", "weights can be shown in pounds")
	sound.use_pounds = false


func _test_guide(state: Node, main: Node) -> void:
	var guide: Control = main._hud.get_children().back()
	state.guide_step = 6
	await _frames(3)
	_check(guide.visible and state.guide_step == 6, "the guide waits until you try the bench")
	guide.saw("bench")
	guide.saw("look")
	await _frames(6)
	_check(state.guide_step == guide.STEPS.size() and not guide.visible, "after the last tip the guide is gone")
	var old_save: Dictionary = state.to_save()
	old_save.erase("guide_step")
	state.from_save(old_save)
	_check(state.guide_step == guide.STEPS.size(), "players with an older save don't get the guide")


func _test_sound() -> void:
	var sound := root.get_node("Sound")
	for file in ["tap", "coin", "pick_up", "rack", "done", "buy", "level_up", "boost", "squeak", "alert", "hit", "miss", "win", "lose"]:
		_check(ResourceLoader.exists("res://assets/sounds/%s.wav" % file), "there is a sound for '%s'" % file)
	sound.set_volume("Music", 0.0)
	_check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "music can be turned off")
	sound.save_settings()
	sound.set_volume("Music", 0.5)
	sound._load_settings()
	_check(sound.volumes["Music"] == 0.0, "volume choices are remembered")


func _test_bench_press(state: Node) -> void:
	var bench: Control = get_nodes_in_group("pausing_menus").filter(func(menu: Node) -> bool: return "gym" in menu)[0]
	state.bench_tries_used = 0
	bench.open()
	_check(paused and bench.visible, "the bench press opens")
	bench._change_weight(5)
	_check(bench._kilos == state.balance.first_bench_weight, "you can't pick far more than your record")
	var gems: int = state.gems
	bench._start_lift()
	await _play_minigame(bench, true)
	_check(state.bench_record == 40 and state.gems == gems + 10 and state.strength_points == 8, "a new record gives strength and gems")
	bench.open()
	bench._start_lift()
	await _play_minigame(bench, false)
	_check(state.bench_record == 40 and state.bench_tries_left() == 3, "a failed lift costs a try, not your record")
	state.today = "2000-01-01"
	_check(state.bench_tries_left() == 5, "tomorrow you get new tries")
	state.strength_points = 100_000
	_check(state.strength_level() == 30 and state.strength_title() == "Iron Legend", "strength stops at the top level")


func _play_minigame(game: Control, well: bool) -> void:
	game._delay = 0.0
	for i in game.hits_needed if well else 3:
		game.meter.marker = game.meter.zone_center if well else 1.0 - game.meter.zone_center
		game.tap()
	while game.visible:
		await process_frame


func _close_party_box() -> void:
	var box: Control = get_nodes_in_group("pausing_menus")[2]
	while box.visible:
		box._next()


func _test_saving(state: Node, saver: Node) -> void:
	state.coins = 1234
	state.coins_on_floor = 6
	state.boosts = {"creatine": 99.5}
	var expected: Dictionary = state.to_save()
	saver.save()
	state.reset()
	saver.load_game()
	_check(state.coins == 1240, "coins left on the floor are saved too")
	expected.coins = 1240
	var loaded: Dictionary = state.to_save()
	_check(JSON.stringify(loaded) == JSON.stringify(expected), "everything comes back after saving and loading")

	saver.save()  # now there is a backup as well
	_write(saver.path, "{ this is not a save")
	state.reset()
	saver.load_game()
	_check(state.coins == 1240, "a damaged save falls back to the backup")
	_write(saver.path, JSON.stringify({"version": 1, "state": {"coins": "lots", "gym_level": 999, "owned": {"bench": 50, "spaceship": 2}, "boosts": 7}}))
	saver.load_game()
	_check(state.coins == 0 and state.gym_level == 10 and state.owned == {"bench": 4}, "strange numbers in a save can't break the game")
	saver.erase()
	saver.load_game()
	_check(state.gym_level == 1 and state.owned.is_empty(), "no save means a new game")


func _write(path: String, words: String) -> void:
	FileAccess.open(path, FileAccess.WRITE).store_string(words)


func _has_pictures(item: Resource) -> bool:
	return range(1, item.costs.size() + 2).all(func(level: int) -> bool: return ResourceLoader.exists("res://assets/gym/%s_%d_menu.png" % [item.id, level]))


func _supplement(state: Node, id: String) -> Resource:
	return state.supplements.filter(func(s: Resource) -> bool: return s.id == id)[0]


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(passed: bool, what: String) -> void:
	print("%s %s" % ["ok  " if passed else "FAIL", what])
	if not passed:
		_failures += 1
