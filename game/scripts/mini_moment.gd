class_name MiniMoment
extends Control
## The base for the short "tap at the right moment" games that solve a member's
## problem. It counts your hits and misses. Each game only adds its own picture.

const MISSES_ALLOWED := 3
const SCREEN := Rect2(75, 190, 300, 400)  # the picture frame in the middle
const MIDDLE := Vector2(225, 385)
const START_DELAY := 0.5  # so the drag that walked you here isn't a tap

# Each game sets these in its _init.
var title := ""
var hint := ""
var hits_needed := 3
var goal_text := ""
var hit_texts := PackedStringArray()  # one for each hit
var miss_text := ""
var lost_text := ""
var speed_up := 1.2  # how much faster it gets after each hit
var zone_shrink := 0.88
var frame_color := Palette.LILAC

var meter := TimingMeter.new()
var hits := 0
var misses := 0

var _problem: Quirk
var _delay := 0.0
var _over := false
var _column := Control.new()
var _picture := Node2D.new()
var _message := Ui.label("", 20, Color.WHITE, true)


func _ready() -> void:
	hide()
	add_to_group(GameMenu.GROUP)
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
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
	_text(Ui.label(title, 36, Palette.YELLOW, true), 80)
	_text(Ui.label(hint, 15, Color.WHITE, true), 135)

	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel", JuicyBox.make(frame_color, 30, 8, 10, false))
	frame.position = SCREEN.position
	frame.size = SCREEN.size
	frame.mouse_filter = MOUSE_FILTER_IGNORE
	_column.add_child(frame)
	build_picture(_column)
	_column.add_child(_picture)
	_picture.draw.connect(func() -> void:
		draw_meter(_picture)
		_draw_score())
	_text(_message, 605)

	var later := Ui.button("Maybe later", Palette.GREY, 16)
	later.position = Vector2(155, 700)
	later.size = Vector2(140, 46)
	later.pressed.connect(func() -> void:
		if not _over:
			_close(false))
	_column.add_child(later)


func open(problem: Quirk = null) -> void:
	if visible:
		return
	_problem = problem
	hits = 0
	misses = 0
	_over = false
	_delay = START_DELAY
	meter.marker = 0.0
	meter.speed = 0.7
	meter.zone_size = 0.24
	meter.move_zone()
	_message.text = goal_text
	show()
	Sound.play_music("minigame")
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
		hits += 1
		Sound.play("hit")
		_message.text = hit_texts[hits - 1]
		on_hit()
		meter.speed *= speed_up
		meter.zone_size *= zone_shrink
		meter.move_zone()
	else:
		misses += 1
		Sound.play("miss")
		_message.text = miss_text if misses < MISSES_ALLOWED else lost_text
	_picture.queue_redraw()
	if hits >= hits_needed or misses >= MISSES_ALLOWED:
		_over = true
		if hits >= hits_needed:
			Poof.confetti(_column, MIDDLE)
		Sound.play("win" if hits >= hits_needed else "lose")
		await get_tree().create_timer(1.1).timeout
		_close(hits >= hits_needed)


func _close(won: bool) -> void:
	_over = true
	hide()
	Sound.play_music("gym")
	GameMenu.unpause_if_done(get_tree())
	on_closed(won)


## What winning or losing means. For most of these, a member's problem.
func on_closed(won: bool) -> void:
	_problem.helped(won)


## The people and things in the frame.
func build_picture(_parent: Control) -> void:
	pass


## The moving marker and its green zone.
func draw_meter(_canvas: Node2D) -> void:
	pass


## Something funny to show for each hit.
func on_hit() -> void:
	pass


func put_person(parent: Control, who: String, at: Vector2, size: float, pose := CharacterRig.Pose.IDLE) -> CharacterRig:
	var rig := CharacterRig.create(who, size)
	rig.pose = pose
	rig.position = at
	parent.add_child(rig)
	return rig


## A sideways bar with a green zone, for games that don't need anything fancier.
func draw_bar(canvas: Node2D, box: Rect2) -> void:
	canvas.draw_rect(box.grow(4), Palette.INK)
	canvas.draw_rect(box, Palette.SOFT)
	var zone := meter.zone_size * box.size.x
	canvas.draw_rect(Rect2(box.position.x + meter.zone_center * box.size.x - zone / 2, box.position.y, zone, box.size.y), Palette.GREEN)
	var x := box.position.x + meter.marker * box.size.x
	canvas.draw_rect(Rect2(x - 6, box.position.y - 11, 12, box.size.y + 22), Palette.INK)
	canvas.draw_rect(Rect2(x - 3, box.position.y - 8, 6, box.size.y + 16), Palette.YELLOW if meter.is_in_zone() else Color.WHITE)


# Hits fill up on the left, misses on the right.
func _draw_score() -> void:
	for i in hits_needed:
		_dot(Vector2(105 + i * 26, 558), Palette.GREEN if i < hits else Color.WHITE)
	for i in MISSES_ALLOWED:
		var at := Vector2(293 + i * 26, 558)
		_dot(at, Palette.RED if i < misses else Color.WHITE)
		if i < misses:
			_picture.draw_line(at - Vector2(4, 4), at + Vector2(4, 4), Color.WHITE, 3.0, true)
			_picture.draw_line(at - Vector2(4, -4), at + Vector2(4, -4), Color.WHITE, 3.0, true)


func _dot(at: Vector2, color: Color) -> void:
	_picture.draw_circle(at, 11.0, Palette.INK)
	_picture.draw_circle(at, 8.5, color)


func _text(label: Label, y: float) -> void:
	label.position = Vector2(0, y)
	label.size = Vector2(450, 30)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_column.add_child(label)
