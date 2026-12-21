class_name BenchPress
extends MiniMoment
## The bench press: pick a weight, then tap while the marker is in the green to push
## the bar up. Five good taps finish the lift. Heavier is faster, with less green.
## Getting stronger makes the same weight feel easier.

const BAR := Rect2(322, 225, 24, 270)
const CHEST := Vector2(200, 385)
const PLATES := [Palette.RED, Palette.SKY, Palette.YELLOW, Palette.LIME]

var gym: Gym

var _kilos := 0
var _choosing := false
var _you: CharacterRig
var _chooser := Ui.panel(Palette.CREAM, 22, 16)
var _weight := Ui.label("", 40)
var _facts := Ui.label("", 15)
var _lift := Ui.button("Lift!", Palette.GREEN, 24)


func _init() -> void:
	title = "BENCH PRESS"
	hint = "Tap when the marker is in the green to push"
	hits_needed = 5
	speed_up = 1.07
	zone_shrink = 0.96
	hit_texts = ["Push!", "Light weight!", "Keep going!", "One more!", "YEAH!"]
	miss_text = "Oof! It's sinking..."
	lost_text = "Not today!"
	frame_color = Palette.GRAPE


func build_picture(parent: Control) -> void:
	var bench := Node2D.new()
	bench.draw.connect(func() -> void:
		bench.draw_rect(Rect2(CHEST.x - 47, 245, 94, 275), Palette.INK)
		bench.draw_rect(Rect2(CHEST.x - 42, 250, 84, 265), Palette.HOT_PINK)
		bench.draw_rect(Rect2(CHEST.x - 34, 258, 8, 249), Color(1, 1, 1, 0.35)))
	parent.add_child(bench)
	_you = put_person(parent, "you", CHEST + Vector2(0, 118), 1.6, CharacterRig.Pose.PRESS)
	_build_chooser.call_deferred(parent)  # last, so it's on top of everything


func open(_problem_to_solve: Quirk = null) -> void:
	if visible:
		return
	super()
	_kilos = GameState.heaviest_allowed()
	_you.press_height = 0.0
	_choosing = true
	_chooser.show()
	_change_weight(0)


func tap() -> void:
	if _choosing:
		return
	super()
	_you.press_height = float(hits) / hits_needed


func on_closed(won: bool) -> void:
	if _choosing:  # closed without lifting anything
		return
	var got := GameState.finish_lift(_kilos, won)
	var words := "+%d strength" % got.strength
	if got.coins:
		words += "  +$%d" % got.coins
	if got.gems:
		words += "  +%d gems" % got.gems
	gym.view.shout(gym.player.position, 112, words, Palette.LIME, 16, 1.6)
	if got.record:
		Sound.vibrate(120)
		gym.view.shout(gym.player.position, 142, "NEW RECORD! " + Ui.weight(_kilos), Palette.YELLOW, 26, 1.6)


func draw_meter(canvas: Node2D) -> void:
	_draw_barbell(canvas)
	if _choosing:
		return
	canvas.draw_rect(BAR.grow(4), Palette.INK)
	canvas.draw_rect(BAR, Palette.SOFT)
	var zone := meter.zone_size * BAR.size.y
	canvas.draw_rect(Rect2(BAR.position.x, _height_of(meter.zone_center) - zone / 2, BAR.size.x, zone), Palette.GREEN)
	var y := _height_of(meter.marker)
	canvas.draw_rect(Rect2(BAR.position.x - 11, y - 6, BAR.size.x + 22, 12), Palette.INK)
	canvas.draw_rect(Rect2(BAR.position.x - 8, y - 3, BAR.size.x + 16, 6), Palette.YELLOW if meter.is_in_zone() else Color.WHITE)


func _height_of(value: float) -> float:
	return BAR.end.y - value * BAR.size.y


# We look down from above, so a bar that goes up comes closer and gets bigger.
func _draw_barbell(canvas: Node2D) -> void:
	var up := _you.press_height
	canvas.draw_set_transform(CHEST + Vector2(0, -8 - up * 34), 0.0, Vector2.ONE * (0.85 + up * 0.25))
	canvas.draw_rect(Rect2(-112, -6, 224, 12), Palette.INK)
	canvas.draw_rect(Rect2(-109, -3, 218, 6), Color.WHITE)
	var plates := clampi(_kilos / 20, 1, 4)
	for side: float in [-1.0, 1.0]:
		for i in plates:
			var tall := 44.0 - i * 6.0
			var center := side * (72.0 + i * 11.0)
			canvas.draw_rect(Rect2(center - 6, -tall, 12, tall * 2), Palette.INK)
			canvas.draw_rect(Rect2(center - 3.5, -tall + 3, 7, tall * 2 - 6), PLATES[i])
	canvas.draw_set_transform(Vector2.ZERO)


func _build_chooser(parent: Control) -> void:
	_chooser.position = Vector2(82, 230)
	_chooser.custom_minimum_size = Vector2(286, 0)
	var words := Ui.column(12)
	var row := Ui.row(12)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for change: int in [-1, 1]:
		var button := Ui.button("+" if change > 0 else "-", Palette.YELLOW, 28)
		button.custom_minimum_size = Vector2(54, 54)
		button.pressed.connect(_change_weight.bind(change))
		row.add_child(button)
	_weight.custom_minimum_size.x = 124
	_weight.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_weight)
	row.move_child(_weight, 1)
	_facts.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lift.custom_minimum_size.y = 58
	_lift.pressed.connect(_start_lift)
	for part: Control in [row, _facts, _lift]:
		words.add_child(part)
	_chooser.add_child(words)
	parent.add_child(_chooser)


func _change_weight(steps: int) -> void:
	var balance := GameState.balance
	_kilos = clampi(_kilos + steps * balance.weight_step, balance.weight_step * 4, GameState.heaviest_allowed())
	_weight.text = Ui.weight(_kilos)
	var tries := GameState.bench_tries_left()
	_facts.text = "Your record: %s\nStrength level %d: %s\nTries left today: %d" % [
		Ui.weight(GameState.bench_record) if GameState.bench_record else "none yet",
		GameState.strength_level(), GameState.strength_title(), tries]
	_lift.disabled = tries == 0
	_lift.text = "Lift!" if tries else "Back tomorrow"
	_message.text = ""


func _start_lift() -> void:
	if GameState.bench_tries_left() == 0:
		return
	var balance := GameState.balance
	var heaviness := _kilos / (balance.easy_weight + balance.easy_weight_per_level * GameState.strength_level())
	meter.speed = clampf(0.75 * heaviness, 0.45, 1.6)
	meter.zone_size = clampf(0.24 / heaviness, 0.1, 0.34)
	if GameState.boost(SupplementData.Effect.LIFTING) > 1.0:
		meter.zone_size *= balance.shake_zone
	meter.move_zone()
	_choosing = false
	_delay = START_DELAY
	_message.text = "Push %s!" % Ui.weight(_kilos)
	_chooser.hide()
