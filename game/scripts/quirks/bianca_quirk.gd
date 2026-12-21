class_name BiancaQuirk
extends Quirk
## Bianca films on the hip-thrust machine and forgets to leave. A queue piles up
## until you help her get the perfect take (the "Wrap It Up!" minigame).
## The Content Corner upgrade makes this happen much less.

const MACHINE := "hipthrust"
const CONTENT_CORNER_LEVEL := 3
const IMPATIENT_WITH_HER := "jade"

var always := false  # the testing cheat sets this

var _hogging := false
var _retry_left := 0.0
var _light := Sprite2D.new()
var _alert := AlertBubble.new()
var _rec := Ui.label("REC", 10, Palette.RED, true)


func _ready() -> void:
	_light.texture = preload("res://assets/icons/ringlight.png")
	_light.scale = Vector2.ONE * CharacterRig.ART_SCALE
	_light.position = Vector2(40, -20)
	add_child(_light)
	_alert.position = Vector2(0, -108)
	add_child(_alert)
	_rec.position = Vector2(24, -86)
	add_child(_rec)
	hide()


func started_using(where: Station) -> void:
	if where.item.id != MACHINE or not gym.can_start_problem():
		return
	var balance := GameState.balance
	var chance := balance.hog_chance_with_corner if where.level() >= CONTENT_CORNER_LEVEL else balance.hog_chance
	if not always and randf() >= chance:
		return
	_hogging = true
	_retry_left = 0.0
	station = where
	member.hog(balance.hog_seconds)
	gym.start_problem(self)
	show()
	PopText.show_at(member.view, Vector2(0, -128), "Just one quick take!", Color.WHITE, 14, 1.5)


func wants_help() -> bool:
	return _hogging and _retry_left <= 0.0


func helped(won: bool) -> void:
	if not won:
		_retry_left = GameState.balance.retry_seconds
		PopText.show_at(member.view, Vector2(0, -128), "One more take!", Color.WHITE, 16, 1.0)
		return
	GameState.befriend(member.data)
	var tip := GameState.pay_for(station.item, GameState.balance.wrap_up_tip)
	gym.drop_coins(tip, member.position)
	GameState.happiness = minf(100.0, GameState.happiness + GameState.balance.solved_happiness)
	for waiting in station.queue:
		waiting.cheer_up()
	gym.view.shout(member.position, 116, "That's a wrap!", Palette.YELLOW, 22, 1.0)
	gym.invite_visitors(randi_range(1, 2))  # free advertising
	_stop()
	member.go_home()


func _physics_process(delta: float) -> void:
	if not _hogging:
		return
	if not station.is_using(member):  # she finally finished by herself
		_stop()
		return
	_retry_left -= delta
	_alert.visible = wants_help()
	_rec.visible = fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.6
	for waiting in station.queue:
		if waiting.data.id == IMPATIENT_WITH_HER:
			waiting.patience_speed = 2.0


func _stop() -> void:
	_hogging = false
	hide()
	for waiting in station.queue:
		waiting.patience_speed = 1.0
	gym.end_problem()
