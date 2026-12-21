extends Node
## The game's memory: your money, gym level, upgrades and boosts.
## Any script can read it by writing "GameState.coins" and so on.
## save_game.gd stores all of this, so your progress is still there next time.

signal changed
signal task_completed(reward: int)
signal upgraded(item: UpgradeData)
signal leveled_up(level: int)
signal look_changed
signal closer_friends(person: MemberData, gem_present: int)
signal boost_started(supplement: SupplementData)

const DATA := "res://data/"
## What you wear in a new game: skin tone, hair, outfit and body build (see LookData.Kind).
const FIRST_LOOK: Array[String] = ["caramel", "teal_cap", "rat_tee", "average"]

var balance: Balance = preload("res://data/balance.tres")
var levels: GymLevels = preload("res://data/gym_levels.tres")
var equipment: Array[EquipmentData] = []
var gym_upgrades: Array[UpgradeData] = []
var regulars: Array[MemberData] = []
var walk_in: MemberData
var supplements: Array[SupplementData] = []
var looks: Array[LookData] = []
var daily_tasks: Array[DailyTaskData] = []
var chores := {}  # chore id -> its ChoreData

var coins := 0
var gems := 0
var gym_level := 1
var gym_xp := 0
var task_progress := 0
var happiness := balance.starting_happiness
var cleanliness := 100.0
var friendship := {}  # regular id -> how many times you helped them
var bench_record := 0  # the heaviest lift in kg
var strength_points := 0
var bench_tries_used := 0
var today := ""  # the day the tries and tasks were counted for
var task_counts := {}  # daily task id -> how far you are today
var tasks_claimed: Array[String] = []  # including "chest"
var look: Array[String] = FIRST_LOOK.duplicate()
var looks_bought: Array[String] = []
var guide_step := 0  # how far you are with Squeak's tips for new players (see Guide)
var login_day := 0  # how many login presents you have opened
var login_claimed_on := ""
var coins_on_floor := 0  # money you haven't picked up yet
var owned := {}  # upgrade id -> level, only for things you have upgraded
var scoops := {}  # supplement id -> how many you have
var boosts := {}  # supplement id -> seconds left, or uses left


func _init() -> void:
	equipment.assign(_load_folder("equipment/"))
	gym_upgrades.assign(_load_folder("gym_upgrades/"))
	supplements.assign(_load_folder("supplements/"))
	looks.assign(_load_folder("looks/"))
	looks.sort_custom(func(a: LookData, b: LookData) -> bool: return a.order < b.order)
	daily_tasks.assign(_load_folder("daily_tasks/"))
	for chore: ChoreData in _load_folder("chores/"):
		chores[chore.id] = chore
	for person: MemberData in _load_folder("members/"):
		if person.is_regular:
			regulars.append(person)
		else:
			walk_in = person


# Boosts only run while you play. Menus pause the game, so they pause these too.
func _process(delta: float) -> void:
	for supplement in supplements:
		if supplement.uses == 0 and boosts.has(supplement.id):
			_run_down(supplement, delta)


func _run_down(supplement: SupplementData, amount: float) -> void:
	boosts[supplement.id] -= amount
	if boosts[supplement.id] <= 0.0:
		boosts.erase(supplement.id)
		changed.emit()


# ---------- Money and the dumbbell task ----------

func add_coins(amount: int) -> void:
	coins += amount
	changed.emit()


func add_gems(amount: int) -> void:
	gems += amount
	changed.emit()


func dumbbells_returned(count: int) -> void:
	task_progress += count
	count_for_tasks("dumbbell", count)
	while task_progress >= balance.task_dumbbells:
		task_progress -= balance.task_dumbbells
		coins += balance.task_reward
		task_completed.emit(balance.task_reward)
		add_xp(balance.task_xp)
	changed.emit()


## What one workout (or check-in) pays, with every bonus included.
func pay_for(item: EquipmentData, member_bonus := 1.0) -> int:
	var amount := item.pay[level_of(item) - 1] * member_bonus * boost(SupplementData.Effect.COIN_PAY)
	if happiness >= balance.happy_from:
		amount *= balance.happy_pay
	elif happiness < balance.unhappy_below:
		amount *= balance.unhappy_pay
	return maxi(1, roundi(amount))


## You helped a regular out. It counts towards your friendship.
func befriend(person: MemberData) -> void:
	var hearts_before := hearts(person)
	friendship[person.id] = helps_for(person.id) + 1
	if hearts(person) > hearts_before:
		var present := balance.heart_gems[hearts_before - 1]
		gems += present
		closer_friends.emit(person, present)
	changed.emit()


## From 1 (you have met) to 4 (best gym buddies).
func hearts(person: MemberData) -> int:
	var count := 1
	for needed in balance.hearts_need:
		if helps_for(person.id) >= needed:
			count += 1
	return count


## Friends pay more than strangers.
func pay_bonus_of(person: MemberData) -> float:
	return person.pay_bonus * (1.0 + balance.heart_pay * (hearts(person) - 1))


## Milo grows up as you help him: 0 is Day One Milo, 1 is Regular Milo, 2 is Legend Milo.
func milo_stage() -> int:
	var stage := 0
	for i in balance.milo_growth.size():
		if helps_for("milo") >= balance.milo_growth[i] and gym_level >= balance.milo_growth_levels[i]:
			stage = i + 1
	return stage


## The pictures someone can wear right now (folder names in assets/characters/).
func looks_of(person: MemberData) -> PackedStringArray:
	return PackedStringArray([person.looks[milo_stage()]]) if person.grows_up else person.looks


func helps_for(id: String) -> int:
	return friendship.get(id, 0)


# ---------- Bench press and strength ----------

## Starts a fresh day if the date has changed since last time.
func check_new_day() -> void:
	var date := Time.get_date_string_from_system()
	if date != today:
		today = date
		bench_tries_used = 0
		task_counts = {}
		tasks_claimed.clear()


# ---------- What you look like ----------

func find_look(id: String) -> LookData:
	return looks.filter(func(item: LookData) -> bool: return item.id == id)[0]


func has_look(item: LookData) -> bool:
	if item.id in looks_bought:
		return true
	if item.coins or item.gems:
		return false
	if item.friend and helps_for(item.friend) < balance.hearts_need[-1]:
		return false
	return strength_level() >= item.strength_level


func can_buy_look(item: LookData) -> bool:
	return not has_look(item) and (item.coins or item.gems) and coins >= item.coins and gems >= item.gems


func buy_look(item: LookData) -> void:
	if can_buy_look(item):
		looks_bought.append(item.id)
		coins -= item.coins
		gems -= item.gems
		wear(item)


func wear(item: LookData) -> void:
	if has_look(item):
		look[item.kind] = item.id
		look_changed.emit()
		changed.emit()


# ---------- Daily tasks and login presents ----------

## The same three for the whole day, picked using the date.
func todays_tasks() -> Array[DailyTaskData]:
	check_new_day()
	var picked: Array[DailyTaskData] = []
	if gym_level < balance.tasks_from_level:
		return picked
	var dice := RandomNumberGenerator.new()
	dice.seed = hash(today)
	var choices := daily_tasks.duplicate()
	while choices and picked.size() < balance.tasks_per_day:
		var task: DailyTaskData = choices.pop_at(dice.randi_range(0, choices.size() - 1))
		if gym_level >= task.from_gym_level or task.id in tasks_claimed:
			picked.append(task)
	return picked


## Scripts call this when you do something a daily task may be counting.
func count_for_tasks(id: String, amount := 1) -> void:
	check_new_day()
	task_counts[id] = task_counts.get(id, 0) + amount
	changed.emit()


func is_task_ready(task: DailyTaskData) -> bool:
	return task_counts.get(task.id, 0) >= task.goal and task.id not in tasks_claimed


func claim_task(task: DailyTaskData) -> void:
	if not is_task_ready(task):
		return
	tasks_claimed.append(task.id)
	coins += task.coins * gym_level
	add_gems(task.gems)


func is_chest_ready() -> bool:
	var tasks := todays_tasks()
	return "chest" not in tasks_claimed and not tasks.is_empty() and tasks.all(func(task: DailyTaskData) -> bool: return task.id in tasks_claimed)


func claim_chest() -> void:
	if is_chest_ready():
		tasks_claimed.append("chest")
		_give_scoops(1)
		add_gems(balance.chest_gems)


func is_login_ready() -> bool:
	check_new_day()
	return login_claimed_on != today


## Missing a day is fine: the presents just wait for you.
func claim_login() -> void:
	if not is_login_ready():
		return
	var day := login_day % balance.login_coins.size()
	login_claimed_on = today
	login_day += 1
	coins += balance.login_coins[day] * gym_level
	_give_scoops(balance.login_scoops[day])
	add_gems(balance.login_gems[day])


## How many presents are waiting on the Today page.
func presents_ready() -> int:
	return int(is_login_ready()) + int(is_chest_ready()) + todays_tasks().filter(is_task_ready).size()


## What the gym earned while the game was closed. Gives you the money too.
func collect_away_coins(seconds_away: float) -> int:
	var minutes := minf(seconds_away / 60.0, balance.away_minutes_limit * boost(SupplementData.Effect.AWAY))
	if minutes < balance.away_minutes_from:
		return 0
	var earned := int(minutes * balance.away_coins_per_minute[gym_level - 1])
	use_boost(SupplementData.Effect.AWAY)
	add_coins(earned)
	return earned


# ---------- Bench press tries ----------

func bench_tries_left() -> int:
	check_new_day()
	return maxi(0, balance.bench_tries_per_day - bench_tries_used)


func heaviest_allowed() -> int:
	return maxi(balance.first_bench_weight, bench_record + balance.most_above_record)


## Your strength level, from 1 upwards. Each level needs more points than the last.
func strength_level() -> int:
	var level := 1
	var points_left := strength_points
	while level < balance.strength_levels and points_left >= level * balance.strength_step:
		points_left -= level * balance.strength_step
		level += 1
	return level


func strength_title() -> String:
	var titles := balance.strength_titles
	return titles[mini((strength_level() - 1) * titles.size() / balance.strength_levels, titles.size() - 1)]


## Hands out the rewards for one try, and tells you what you got.
func finish_lift(kilos: int, won: bool) -> Dictionary:
	bench_tries_used += 1
	count_for_tasks("lift")
	var got := {"strength": kilos / 5 if won else 2, "coins": 0, "gems": 0, "record": won and kilos > bench_record}
	if won:
		var bench_level: int = owned.get("bench", 1)
		got.coins = roundi(kilos * gym_level * balance.lift_pay * (1.0 + balance.bench_upgrade_bonus * (bench_level - 1)))
	if got.record:
		var milestones := kilos / balance.milestone_kg - bench_record / balance.milestone_kg
		got.gems = milestones * balance.milestone_gems
		bench_record = kilos
	got.strength = roundi(got.strength * boost(SupplementData.Effect.LIFTING))
	use_boost(SupplementData.Effect.LIFTING)
	strength_points += got.strength
	coins += got.coins
	gems += got.gems
	changed.emit()
	return got


# ---------- Upgrades ----------

func all_upgrades() -> Array[UpgradeData]:
	var all: Array[UpgradeData] = []
	all.assign(equipment.filter(func(item: EquipmentData) -> bool: return not item.costs.is_empty()))
	all.append_array(gym_upgrades)
	return all


func level_of(item: UpgradeData) -> int:
	return owned.get(item.id, item.first_level)


func is_maxed(item: UpgradeData) -> bool:
	return level_of(item) >= item.max_level()


## The price of the next step. Check is_maxed first.
func cost_of(item: UpgradeData) -> int:
	return item.costs[level_of(item) - item.first_level]


## The gym level you need before the next step can be bought.
func level_needed_for(item: UpgradeData) -> int:
	return item.needs_gym_level[level_of(item) - item.first_level]


func can_buy(item: UpgradeData) -> bool:
	return not is_maxed(item) and gym_level >= level_needed_for(item) and coins >= cost_of(item)


func buy(item: UpgradeData) -> bool:
	if not can_buy(item):
		return false
	var step := level_of(item) - item.first_level
	coins -= item.costs[step]
	count_for_tasks("upgrade")
	owned[item.id] = level_of(item) + 1
	upgraded.emit(item)
	add_xp(item.xp[step])
	return true


## The special number an upgrade controls right now, for example value_of("sneakers").
func value_of(id: String) -> float:
	for item in all_upgrades():
		if item.id == id:
			return item.value_at(level_of(item))
	push_error("There is no upgrade called '%s'" % id)
	return 0.0


func is_open(item: EquipmentData) -> bool:
	return gym_level >= item.unlock_level


func walk_speed() -> float:
	return balance.walk_speed * value_of("sneakers") * boost(SupplementData.Effect.WALK_SPEED)


func carry_limit() -> int:
	return balance.carry_limit + int(value_of("arms"))


func capacity() -> int:
	return levels.capacity[gym_level - 1] + int(value_of("treadmill"))


## Happy gyms and big signs bring people in faster.
func seconds_between_visitors() -> float:
	var mood := lerpf(1.6, 0.9, happiness / 100.0)
	return levels.seconds_between_visitors[gym_level - 1] * mood / value_of("sign")


# ---------- Gym levels ----------

func gym_level_name() -> String:
	return levels.names[gym_level - 1]


func is_top_level() -> bool:
	return gym_level >= levels.last_level()


func xp_needed() -> int:
	return 0 if is_top_level() else levels.xp_to_next[gym_level - 1]


func add_xp(amount: int) -> void:
	if is_top_level():
		changed.emit()
		return
	gym_xp += amount
	while not is_top_level() and gym_xp >= xp_needed():
		gym_xp -= xp_needed()
		gym_level += 1
		gems += levels.gem_reward[gym_level - 1]
		for supplement in supplements:
			if supplement.from_gym_level == gym_level:
				scoops[supplement.id] = scoops_of(supplement) + 3
			elif supplement.from_gym_level < gym_level:
				scoops[supplement.id] = scoops_of(supplement) + levels.scoop_reward[gym_level - 1]
		leveled_up.emit(gym_level)
	if is_top_level():
		gym_xp = 0
	changed.emit()


## The new things a level brings, as short lines for the menus.
func unlocks_at(level: int) -> PackedStringArray:
	var news := PackedStringArray()
	for item in equipment:
		if item.unlock_level == level:
			news.append(item.display_name)
	for person in regulars:
		if person.arrives_at_level == level:
			news.append("%s joins the gym" % person.display_name)
	if level == balance.bench_from_level:
		news.append("Bench press records")
	if level == balance.squeak_from_level:
		news.append("Squeak the helper rat")
	if level == supplements_level():
		news.append("The Supps menu")
	if level == balance.tasks_from_level:
		news.append("Daily tasks")
	for supplement in supplements:
		if supplement.from_gym_level == level and level > supplements_level():
			news.append("%s in the Supps menu" % supplement.display_name)
	if all_upgrades().any(func(item: UpgradeData) -> bool: return level in item.needs_gym_level):
		news.append("New upgrades to buy")
	return news


# ---------- Supplements ----------

## The Supps menu opens at the first level that gives you scoops.
func supplements_level() -> int:
	for i in levels.scoop_reward.size():
		if levels.scoop_reward[i] > 0:
			return i + 1
	return 1


func scoops_of(supplement: SupplementData) -> int:
	return scoops.get(supplement.id, 0)


func boost_left(supplement: SupplementData) -> float:
	return boosts.get(supplement.id, 0.0)


func is_supplement_open(supplement: SupplementData) -> bool:
	return gym_level >= supplement.from_gym_level


func can_buy_scoop(supplement: SupplementData) -> bool:
	return is_supplement_open(supplement) and gems >= balance.scoop_gems


func buy_scoop(supplement: SupplementData) -> void:
	if can_buy_scoop(supplement):
		scoops[supplement.id] = scoops_of(supplement) + 1
		add_gems(-balance.scoop_gems)


# Free scoops of everything you have unlocked.
func _give_scoops(count: int) -> void:
	for supplement in supplements:
		if is_supplement_open(supplement):
			scoops[supplement.id] = scoops_of(supplement) + count


## Taking the same one again adds time (up to a limit) instead of extra power.
func can_take(supplement: SupplementData) -> bool:
	if supplement.uses:
		return scoops_of(supplement) > 0 and boost_left(supplement) == 0.0
	return scoops_of(supplement) > 0 and boost_left(supplement) + supplement.duration_seconds <= balance.boost_time_limit


func take_scoop(supplement: SupplementData) -> bool:
	if not can_take(supplement):
		return false
	scoops[supplement.id] -= 1
	boosts[supplement.id] = float(supplement.uses) if supplement.uses else boost_left(supplement) + supplement.duration_seconds
	boost_started.emit(supplement)
	changed.emit()
	return true


## How strong a kind of boost is right now. 1 means no boost.
func boost(effect: SupplementData.Effect) -> float:
	var strength := 1.0
	for supplement in supplements:
		if supplement.effect == effect and boost_left(supplement) > 0.0:
			strength *= supplement.strength
	return strength


## Call this when something that lasts a number of uses has been used once.
func use_boost(effect: SupplementData.Effect) -> void:
	for supplement in supplements:
		if supplement.effect == effect and supplement.uses and boosts.has(supplement.id):
			_run_down(supplement, 1.0)


# ---------- Saving and starting over ----------

func to_save() -> Dictionary:
	return {
		"coins": coins + coins_on_floor,  # so closing the game never loses money
		"gems": gems,
		"gym_level": gym_level,
		"gym_xp": gym_xp,
		"task_progress": task_progress,
		"happiness": happiness,
		"friendship": friendship.duplicate(),
		"bench_record": bench_record,
		"strength_points": strength_points,
		"bench_tries_used": bench_tries_used,
		"today": today,
		"task_counts": task_counts.duplicate(),
		"tasks_claimed": tasks_claimed.duplicate(),
		"look": look.duplicate(),
		"looks_bought": looks_bought.duplicate(),
		"guide_step": guide_step,
		"login_day": login_day,
		"login_claimed_on": login_claimed_on,
		"owned": owned.duplicate(),
		"scoops": scoops.duplicate(),
		"boosts": boosts.duplicate(),
	}


## Reads a save. Anything missing or strange falls back to a safe value, so an old
## or damaged save can't break the game.
func from_save(data: Dictionary) -> void:
	_clear()
	coins = maxi(0, int(_number(data, "coins")))
	gems = maxi(0, int(_number(data, "gems")))
	gym_level = clampi(int(_number(data, "gym_level", 1)), 1, levels.last_level())
	gym_xp = clampi(int(_number(data, "gym_xp")), 0, maxi(0, xp_needed() - 1))
	task_progress = clampi(int(_number(data, "task_progress")), 0, balance.task_dumbbells - 1)
	happiness = clampf(_number(data, "happiness", balance.starting_happiness), 0.0, 100.0)
	bench_record = maxi(0, int(_number(data, "bench_record")))
	strength_points = maxi(0, int(_number(data, "strength_points")))
	bench_tries_used = maxi(0, int(_number(data, "bench_tries_used")))
	today = data.today if data.get("today") is String else ""
	var saved_counts := _section(data, "task_counts")
	for task in daily_tasks:
		if saved_counts.has(task.id):
			task_counts[task.id] = maxi(0, int(_number(saved_counts, task.id)))
	if data.get("tasks_claimed") is Array:
		for id: Variant in data.tasks_claimed:
			tasks_claimed.append(str(id))
	for item in looks:
		if data.get("looks_bought") is Array and item.id in data.looks_bought:
			looks_bought.append(item.id)
	# Saves from before there was a guide belong to people who know the game.
	guide_step = maxi(0, int(_number(data, "guide_step", Guide.STEPS.size())))
	login_day = maxi(0, int(_number(data, "login_day")))
	login_claimed_on = data.login_claimed_on if data.get("login_claimed_on") is String else ""
	var saved_friends := _section(data, "friendship")
	for person in regulars:
		if saved_friends.has(person.id):
			friendship[person.id] = maxi(0, int(_number(saved_friends, person.id)))
	var saved_levels := _section(data, "owned")
	for item in all_upgrades():
		if saved_levels.has(item.id):
			owned[item.id] = clampi(int(_number(saved_levels, item.id)), item.first_level, item.max_level())
	var saved_scoops := _section(data, "scoops")
	for item in looks:  # after friendship and strength, which unlock some of them
		if data.get("look") is Array and item.id in data.look and has_look(item):
			look[item.kind] = item.id
	var saved_boosts := _section(data, "boosts")
	for supplement in supplements:
		scoops[supplement.id] = maxi(0, int(_number(saved_scoops, supplement.id)))
		var time_left := clampf(_number(saved_boosts, supplement.id), 0.0, balance.boost_time_limit)
		if time_left > 0.0:
			boosts[supplement.id] = time_left
	changed.emit()


func reset() -> void:
	_clear()
	changed.emit()


func _clear() -> void:
	coins = 0
	gems = 0
	gym_level = 1
	gym_xp = 0
	task_progress = 0
	happiness = balance.starting_happiness
	cleanliness = 100.0
	friendship = {}
	bench_record = 0
	strength_points = 0
	bench_tries_used = 0
	today = ""
	task_counts = {}
	tasks_claimed = []
	look = FIRST_LOOK.duplicate()
	looks_bought = []
	guide_step = 0
	login_day = 0
	login_claimed_on = ""
	coins_on_floor = 0
	owned = {}
	scoops = {}
	boosts = {}


func _number(data: Dictionary, key: String, fallback := 0.0) -> float:
	var value: Variant = data.get(key)
	return float(value) if (value is float or value is int) and is_finite(value) else fallback


func _section(data: Dictionary, key: String) -> Dictionary:
	var value: Variant = data.get(key)
	return value if value is Dictionary else {}


func _load_folder(folder: String) -> Array:
	var items := []
	for file in ResourceLoader.list_directory(DATA + folder):
		items.append(load(DATA + folder + file))
	return items
