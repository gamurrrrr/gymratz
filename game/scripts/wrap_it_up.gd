class_name WrapItUp
extends Control
## "Wrap It Up!": you are the director. A focus ring grows and shrinks on Bianca's
## phone. Tap when it lines up with the green ring. Three good shots make the
## perfect take. Three blurry ones and she wants another go later.

const SHOTS_NEEDED := 3
const MISSES_ALLOWED := 3
const PHONE := Rect2(75, 190, 300, 400)
const MIDDLE := Vector2(225, 385)
const SMALLEST_RING := 35.0
const BIGGEST_RING := 135.0
const START_DELAY := 0.5  # so the drag that walked you here isn't a tap

var meter := TimingMeter.new()
var shots := 0
var misses := 0

var _problem: Quirk
var _delay := 0.0
var _over := false
var _column := Control.new()
var _picture := Node2D.new()
var _message := Ui.label("", 20, Color.WHITE, true)


func _init() -> void:
	hide()
	add_to_group(GameMenu.GROUP)
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(Palette.INK, 0.8)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	dim.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(dim)

	# Everything else sits in a phone-shaped area in the middle of the screen.
	_column.set_anchors_preset(PRESET_CENTER)
	_column.offset_left = -225
	_column.offset_top = -400
	_column.offset_right = 225
	_column.offset_bottom = 400
	_column.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_column)
	_text(Ui.label("WRAP IT UP!", 36, Palette.YELLOW, true), 80)
	_text(Ui.label("Tap when the ring lines up with the green one", 15, Color.WHITE, true), 135)

	var phone := Panel.new()
	phone.add_theme_stylebox_override("panel", JuicyBox.make(Palette.LILAC, 30, 8, 10, false))
	phone.position = PHONE.position
	phone.size = PHONE.size
	phone.mouse_filter = MOUSE_FILTER_IGNORE
	_column.add_child(phone)
	var bianca := CharacterRig.create("bianca", 1.7)
	bianca.pose = CharacterRig.Pose.FLEX
	bianca.position = MIDDLE + Vector2(0, 105)
	_column.add_child(bianca)
	_column.add_child(_picture)
	_picture.draw.connect(_draw_picture)
	_text(_message, 605)

	var later := Ui.button("Maybe later", Palette.GREY, 16)
	later.position = Vector2(155, 700)
	later.size = Vector2(140, 46)
	later.pressed.connect(func() -> void:
		if not _over:
			_close(false))
	_column.add_child(later)


func open(problem: Quirk) -> void:
	if visible:
		return
	_problem = problem
	shots = 0
	misses = 0
	_over = false
	_delay = START_DELAY
	meter.marker = 0.0
	meter.speed = 0.7
	meter.zone_size = 0.24
	meter.move_zone()
	_message.text = "Get %d good shots" % SHOTS_NEEDED
	show()
	get_tree().paused = true


func _process(delta: float) -> void:
	if not visible or _over:
		return
	_delay -= delta
	meter.advance(delta)
	_picture.queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tap()


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_accept"):
		tap()
		get_viewport().set_input_as_handled()


func tap() -> void:
	if _over or _delay > 0.0:
		return
	if meter.is_in_zone():
		shots += 1
		_message.text = ["", "Nice shot!", "Gorgeous!", "PERFECT TAKE!"][shots]
		meter.speed *= 1.2
		meter.zone_size *= 0.88
		meter.move_zone()
	else:
		misses += 1
		_message.text = "Blurry!" if misses < MISSES_ALLOWED else "One more take..."
	_picture.queue_redraw()
	if shots >= SHOTS_NEEDED or misses >= MISSES_ALLOWED:
		_over = true
		if shots >= SHOTS_NEEDED:
			Poof.confetti(_column, MIDDLE)
		await get_tree().create_timer(1.1).timeout
		_close(shots >= SHOTS_NEEDED)


func _close(won: bool) -> void:
	_over = true
	hide()
	GameMenu.unpause_if_done(get_tree())
	_problem.helped(won)


func _draw_picture() -> void:
	# The target ring, and the moving focus ring. The focus ring gets thicker as well
	# as changing colour when it lines up.
	var target := _ring_size(meter.zone_center)
	var thickness := meter.zone_size * (BIGGEST_RING - SMALLEST_RING)
	_picture.draw_arc(MIDDLE, target, 0, TAU, 72, Color(Palette.GREEN, 0.55), thickness, true)
	var good := meter.is_in_zone()
	_picture.draw_arc(MIDDLE, _ring_size(meter.marker), 0, TAU, 72, Palette.INK, 13.0 if good else 8.0, true)
	_picture.draw_arc(MIDDLE, _ring_size(meter.marker), 0, TAU, 72, Palette.YELLOW if good else Color.WHITE, 7.0 if good else 3.5, true)
	# Good shots fill up on the left, blurry ones on the right.
	for i in SHOTS_NEEDED:
		_dot(Vector2(105 + i * 26, 558), Palette.GREEN if i < shots else Color.WHITE)
	for i in MISSES_ALLOWED:
		var at := Vector2(293 + i * 26, 558)
		_dot(at, Palette.RED if i < misses else Color.WHITE)
		if i < misses:
			_picture.draw_line(at - Vector2(4, 4), at + Vector2(4, 4), Color.WHITE, 3.0, true)
			_picture.draw_line(at - Vector2(4, -4), at + Vector2(4, -4), Color.WHITE, 3.0, true)


func _dot(at: Vector2, color: Color) -> void:
	_picture.draw_circle(at, 11.0, Palette.INK)
	_picture.draw_circle(at, 8.5, color)


func _ring_size(value: float) -> float:
	return lerpf(SMALLEST_RING, BIGGEST_RING, value)


func _text(label: Label, y: float) -> void:
	label.position = Vector2(0, y)
	label.size = Vector2(450, 30)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_column.add_child(label)
