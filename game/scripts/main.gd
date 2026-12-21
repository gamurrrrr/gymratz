extends Node
## Starts the game: loads your save, then adds the gym floor, joystick, top bar
## and menus, plus the test-only bug button.

const COLUMN_WIDTH := 450.0
const FEEDBACK_SCRIPT := "res://scripts/debug/feedback.gd"

var _gym: Gym
var _hud := Hud.new()
var _joystick := Joystick.new()


func _ready() -> void:
	SaveGame.load_game()  # first, because the gym is built from it
	_gym = Gym.new()
	add_child(_gym)
	_gym.player.joystick = _joystick
	_hud.gym = _gym

	var layer := CanvasLayer.new()
	add_child(layer)
	layer.add_child(_joystick)
	var pointer := ProblemPointer.new()
	pointer.gym = _gym
	layer.add_child(pointer)
	layer.add_child(_hud)
	var upgrades := UpgradeMenu.new()
	var supps := SuppsMenu.new()
	var party := LevelUpBox.new()
	for menu: Control in [upgrades, supps, party]:
		layer.add_child(menu)
		menu.visibility_changed.connect(_joystick.release)
	# Each regular with a "!" problem has their own little game.
	var games := {"bianca": WrapItUp.new(), "kai": Photobomb.new(), "dot": OfferTheSpot.new()}
	for game: MiniMoment in games.values():
		layer.add_child(game)
		game.visibility_changed.connect(_joystick.release)
	_gym.help_offered.connect(func(problem: Quirk) -> void: games[problem.member.data.id].open(problem))
	var members := MembersMenu.new()
	layer.add_child(members)
	members.visibility_changed.connect(_joystick.release)
	_hud.members_pressed.connect(members.open)
	var bench := BenchPress.new()
	bench.gym = _gym
	layer.add_child(bench)
	bench.visibility_changed.connect(_joystick.release)
	_hud.bench_pressed.connect(bench.open)
	var settings := SettingsMenu.new()
	layer.add_child(settings)
	settings.visibility_changed.connect(_joystick.release)
	_hud.settings_pressed.connect(settings.open)
	Sound.play_music("gym")
	var today := TodayMenu.new()
	layer.add_child(today)
	today.visibility_changed.connect(_joystick.release)
	_hud.today_pressed.connect(today.open)
	var look := LookMenu.new()
	layer.add_child(look)
	look.visibility_changed.connect(_joystick.release)
	_hud.look_pressed.connect(look.open)
	_hud.upgrades_pressed.connect(upgrades.open)
	_hud.supps_pressed.connect(supps.open)

	var guide := Guide.new()
	guide.gym = _gym
	_hud.add_child(guide)
	_hud.bench_pressed.connect(guide.saw.bind("bench"))
	_hud.look_pressed.connect(guide.saw.bind("look"))

	var earned := GameState.collect_away_coins(SaveGame.seconds_away)
	if earned:
		party.announce("WELCOME BACK!", "While you were gone,\nyour gym earned $%s" % Ui.number(earned))

	get_viewport().size_changed.connect(_fit_screen)
	_fit_screen()

	# The bug button only exists in test builds. Real players never see it.
	if OS.is_debug_build():
		var feedback: CanvasLayer = load(FEEDBACK_SCRIPT).new()
		feedback.opened.connect(_joystick.release)
		add_child(feedback)


# The gym fills the whole window. The buttons stay in a phone-shaped column in the middle.
func _fit_screen() -> void:
	var view := get_viewport().get_visible_rect().size
	var left := maxf(0.0, (view.x - COLUMN_WIDTH) / 2.0)
	_hud.position.x = left
	_hud.set_height(view.y)
