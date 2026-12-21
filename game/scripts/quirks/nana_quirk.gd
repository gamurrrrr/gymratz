class_name NanaQuirk
extends ProblemQuirk
## Do not take Nana Dot's deadlift spot. She stares at whoever is on it, and after
## a while they run away. Move them politely first (the "Offer the Spot" minigame).
## She also slips you a gem now and then, and brings cookies: everyone is happier
## while the plate is there, and you get a tip for tasting one.

const MACHINE := "platform"
const COOKIE_SPOT := Vector2(392, 652)  # beside the reception desk

var _tension := 0.0  # 1 means they run
var _victim: Member
var _meter := Node2D.new()


func _ready() -> void:
	super()
	_meter.position = Vector2(0, -84)
	_meter.z_index = 25
	_meter.draw.connect(func() -> void:
		_meter.draw_rect(Rect2(-20, 0, 40, 9), Palette.INK)
		_meter.draw_rect(Rect2(-18, 2, 36 * _tension, 5), Palette.RED))
	add_child(_meter)


func finished_using(where: Station) -> void:
	if where.item.kind == EquipmentData.Kind.CHECK_IN and randf() < GameState.balance.cookie_chance:
		var cookies := gym.add_chore("cookies", COOKIE_SPOT)
		if cookies:
			cookies.seconds_left = GameState.balance.cookie_seconds
			say("I baked cookies, dears!")
	if where.item.id == MACHINE:
		gym.add_chore("chalk", where.item.spots[0] + Vector2(24, 14))
		if randf() < GameState.balance.gem_tip_chance:
			GameState.add_gems(1)
			gym.view.shout(member.position, 116, "+1 gem, dear!", Palette.HOT_PINK, 18, 0.8)


func still_happening() -> bool:
	return is_instance_valid(_victim) and _victim.station == station and station.is_using(_victim) and station.queue.has(member)


func solved() -> void:
	gym.move_elsewhere(_victim)
	_victim.cheer_up()
	gym.view.shout(member.position, 116, "Such good manners!", Palette.YELLOW, 18, 1.0)
	stop()


# Being impolite is as bad as not helping at all.
func failed() -> void:
	_scare()


func _physics_process(delta: float) -> void:
	if _active:
		_tension += delta / GameState.balance.stare_seconds
		_meter.queue_redraw()
	super(delta)
	if _active:
		member.cheer_up_quietly()  # she can stare all day
		if _tension >= 1.0:
			_scare()
	elif member.station and member.station.item.id == MACHINE and member.is_waiting() and gym.can_start_problem():
		_victim = member.station.someone_using()
		if _victim:
			_tension = 0.0
			start(member.station)
			say("That's MY spot, dear.")


func _scare() -> void:
	var runner := _victim
	stop()
	GameState.happiness = maxf(0.0, GameState.happiness - GameState.balance.walk_out_unhappiness)
	PopText.show_at(runner.view, Vector2(0, -106), "Aaah!", Palette.RED, 18, 0.6)
	runner.go_home()
