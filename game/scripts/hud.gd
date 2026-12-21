class_name Hud
extends Control
## What's always on screen: gym level, money, happiness, your task, the menu
## buttons, and a countdown for each active boost.

signal upgrades_pressed
signal supps_pressed
signal members_pressed
signal bench_pressed
signal settings_pressed
signal today_pressed
signal look_pressed

const BUTTON_SIZE := Vector2(64, 60)

var gym: Gym

var _coins := Ui.label("", 18, Color.WHITE)
var _gems := Ui.label("", 18, Color.WHITE)
var _level := Ui.label("", 13, Color.WHITE, true)
var _level_name := Ui.label("", 11, Color.WHITE, true)
var _xp_bar := Ui.bar(Palette.LIME)
var _happiness := Ui.label("", 13)
var _cleanliness := Ui.label("", 13)
var _members := Ui.label("", 13)
var _task_count := Ui.label("", 13)
var _task_bar := Ui.bar(Palette.YELLOW)
var _bottom := Control.new()  # moves so it hugs the bottom of tall screens
var _upgrade_badge: PanelContainer
var _upgrade_count := Ui.label("", 12, Color.WHITE)
var _bench_label: Label
var _bench_icon: TextureRect
var _today_badge: PanelContainer
var _today_count := Ui.label("", 12, Color.WHITE)
var _supps_label: Label
var _supps_icon: TextureRect
var _boosts := Ui.column(4)


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var portrait := Portrait.new()
	portrait.pressed.connect(look_pressed.emit)
	_put(portrait, Vector2(8, 6), Vector2(60, 60))
	_put(Ui.icon("shirt", 28), Vector2(1, 42))
	_put(Ui.label("The Rat Shack", 16, Color.WHITE, true), Vector2(74, 4))
	_put(_level_name, Vector2(74, 25))
	_put(_xp_bar, Vector2(74, 45), Vector2(138, 13))
	_pill(Rect2(38, 46, 34, 24), Palette.HOT_PINK)
	_put(_level, Vector2(38, 46), Vector2(34, 20))
	_level.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	_pill(Rect2(222, 8, 118, 38), Palette.PILL)
	_put(Ui.icon("coin", 38), Vector2(218, 6))
	_put(_coins, Vector2(260, 13))
	_pill(Rect2(352, 8, 88, 38), Palette.PILL)
	_put(Ui.icon("gem", 36), Vector2(350, 7))
	_put(_gems, Vector2(390, 13))

	var stats := {"heart": _happiness, "sparkle": _cleanliness, "person": _members}
	for i in 3:
		var left := 8 + i * 71
		_pill(Rect2(left, 74, 67, 28), Palette.CREAM)
		_put(Ui.icon(stats.keys()[i], 24), Vector2(left + 3, 75))
		_put(stats.values()[i], Vector2(left + 28, 78))

	_pill(Rect2(222, 60, 218, 42), Color.WHITE)
	_put(Ui.icon("dumbbell", 42), Vector2(228, 58))
	_put(Ui.label("Return %d dumbbells" % GameState.balance.task_dumbbells, 13), Vector2(276, 62))
	_put(_task_count, Vector2(405, 78))
	_task_bar.max_value = GameState.balance.task_dumbbells
	_put(_task_bar, Vector2(276, 82), Vector2(122, 12))

	var settings := Ui.button("", Palette.LILAC)
	_put(settings, Vector2(398, 112), Vector2(42, 42))
	settings.pressed.connect(settings_pressed.emit)
	var gear := Ui.icon("gear", 28)
	gear.position = Vector2(7, 5)
	settings.add_child(gear)

	_build_bottom()
	GameState.changed.connect(_refresh)
	GameState.task_completed.connect(func(reward: int) -> void:
		PopText.show_at(self, Vector2(225, 300), "Task done! +$%d" % reward, Palette.YELLOW, 30))
	_refresh()
	_process(0.0)  # in case the game starts paused, with a welcome message


## Called when the window changes size.
func set_height(height: float) -> void:
	_bottom.position.y = height


# These change all the time, so they are read every frame instead of on a signal.
func _process(_delta: float) -> void:
	_happiness.text = "%d%%" % roundi(GameState.happiness)
	_cleanliness.text = "%d%%" % roundi(GameState.cleanliness)
	_members.text = "%d/%d" % [gym.members_inside(), GameState.capacity()]
	for i in GameState.supplements.size():
		var left := GameState.boost_left(GameState.supplements[i])
		var pill: PanelContainer = _boosts.get_child(i)
		pill.visible = left > 0.0
		pill.get_child(0).get_child(1).text = "x%d" % roundi(left) if GameState.supplements[i].uses else Ui.clock(left)


func _refresh() -> void:
	_coins.text = Ui.number(GameState.coins)
	_gems.text = Ui.number(GameState.gems)
	_level.text = str(GameState.gym_level)
	_level_name.text = GameState.gym_level_name()
	_xp_bar.max_value = maxi(1, GameState.xp_needed())
	_xp_bar.value = _xp_bar.max_value if GameState.is_top_level() else GameState.gym_xp
	_task_count.text = "%d/%d" % [GameState.task_progress, GameState.balance.task_dumbbells]
	_task_bar.value = GameState.task_progress

	var affordable := GameState.all_upgrades().filter(GameState.can_buy).size()
	_upgrade_badge.visible = affordable > 0
	_upgrade_count.text = str(affordable)
	var bench_open := GameState.gym_level >= GameState.balance.bench_from_level
	_bench_label.text = "Bench" if bench_open else "Level %d" % GameState.balance.bench_from_level
	_bench_icon.texture = load("res://assets/icons/%s.png" % ("barbell" if bench_open else "lock"))
	var presents := GameState.presents_ready()
	_today_badge.visible = presents > 0
	_today_count.text = str(presents)
	var supps_open := GameState.gym_level >= GameState.supplements_level()
	_supps_label.text = "Supps" if supps_open else "Level %d" % GameState.supplements_level()
	_supps_icon.texture = load("res://assets/icons/%s.png" % ("shaker" if supps_open else "lock"))


func _build_bottom() -> void:
	add_child(_bottom)
	_bottom.mouse_filter = MOUSE_FILTER_IGNORE
	_menu_button(Vector2(41, -84), "up", "Upgrade", Palette.GREEN, upgrades_pressed.emit)
	var supps := _menu_button(Vector2(269, -84), "shaker", "Supps", Palette.HOT_PINK, func() -> void:
		if GameState.gym_level >= GameState.supplements_level():
			supps_pressed.emit())
	_menu_button(Vector2(117, -84), "cards", "Members", Palette.SKY, members_pressed.emit)
	var bench := _menu_button(Vector2(193, -84), "barbell", "Bench", Palette.ORANGE, func() -> void:
		if GameState.gym_level >= GameState.balance.bench_from_level:
			bench_pressed.emit())
	_bench_icon = bench[0]
	_bench_label = bench[1]
	_supps_icon = supps[0]
	_supps_label = supps[1]

	_menu_button(Vector2(345, -84), "calendar", "Today", Palette.YELLOW, today_pressed.emit)
	_upgrade_badge = _badge(_upgrade_count, Vector2(89, -94))
	_today_badge = _badge(_today_count, Vector2(393, -94))

	_boosts.position = Vector2(8, -96)
	_boosts.grow_vertical = GROW_DIRECTION_BEGIN
	for supplement in GameState.supplements:
		var pill := Ui.panel(Palette.PILL, 14, 3)
		var row := Ui.row(4)
		row.add_child(Ui.picture(supplement.icon, Vector2(32, 32)))
		row.add_child(Ui.label("", 15, Color.WHITE))
		pill.add_child(row)
		pill.hide()
		_boosts.add_child(pill)
	_bottom.add_child(_boosts)


# The little red number on a button.
func _badge(count: Label, at: Vector2) -> PanelContainer:
	var badge := Ui.panel(Palette.RED, 11, 3)
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count.custom_minimum_size.x = 16
	badge.add_child(count)
	badge.position = at
	_bottom.add_child(badge)
	return badge


# Gives back the button's picture and words, in case they need to change later.
func _menu_button(at: Vector2, icon_name: String, words: String, color: Color, action: Callable) -> Array:
	var button := Ui.button("", color)
	button.position = at
	button.size = BUTTON_SIZE
	button.pressed.connect(action)
	_bottom.add_child(button)
	var image := Ui.icon(icon_name, 44)
	image.position = Vector2(10, 5)
	button.add_child(image)
	var text := Ui.label(words, 13, Color.WHITE, true)
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.position = Vector2(-10, 57)
	text.size = Vector2(BUTTON_SIZE.x + 20, 20)
	button.add_child(text)
	return [image, text]


func _put(thing: Control, at: Vector2, box := Vector2.ZERO) -> void:
	thing.position = at
	add_child(thing)
	if box:
		thing.size = box


func _pill(rect: Rect2, color: Color) -> void:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", JuicyBox.make(color, 17 if rect.size.y > 30 else 12))
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	_put(panel, rect.position, rect.size)
