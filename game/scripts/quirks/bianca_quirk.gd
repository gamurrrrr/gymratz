class_name BiancaQuirk
extends ProblemQuirk
## Bianca films on the hip-thrust machine and forgets to leave. A queue piles up
## until you help her get the perfect take (the "Wrap It Up!" minigame).
## The Content Corner upgrade makes this happen much less.

const MACHINE := "hipthrust"
const CONTENT_CORNER_LEVEL := 3
const IMPATIENT_WITH_HER := "jade"

var _light := Sprite2D.new()
var _rec := Ui.label("REC", 10, Palette.RED, true)


func _ready() -> void:
	super()
	_light.texture = preload("res://assets/icons/ringlight.png")
	_light.scale = Vector2.ONE * CharacterRig.ART_SCALE
	_light.position = Vector2(40, -20)
	add_child(_light)
	_rec.position = Vector2(24, -86)
	add_child(_rec)


func started_using(where: Station) -> void:
	if where.item.id != MACHINE or not gym.can_start_problem():
		return
	var balance := GameState.balance
	var chance := balance.hog_chance_with_corner if where.level() >= CONTENT_CORNER_LEVEL else balance.hog_chance
	if always or randf() < chance:
		member.hog(balance.hog_seconds)
		start(where)
		say("Just one quick take!")


func solved() -> void:
	gym.drop_coins(GameState.pay_for(station.item, GameState.balance.wrap_up_tip), member.position)
	for waiting in station.queue:
		waiting.cheer_up()
	gym.view.shout(member.position, 116, "That's a wrap!", Palette.YELLOW, 22, 1.0)
	gym.invite_visitors(randi_range(1, 2))  # free advertising
	stop()
	member.go_home()


func failed() -> void:
	say("One more take!", 1.0)


func stop() -> void:
	for waiting in station.queue:
		waiting.patience_speed = 1.0
	super()


func _physics_process(delta: float) -> void:
	super(delta)
	if not _active:
		return
	_rec.visible = fmod(Time.get_ticks_msec() / 1000.0, 1.0) < 0.6
	for waiting in station.queue:
		if waiting.data.id == IMPATIENT_WITH_HER:
			waiting.patience_speed = 2.0
