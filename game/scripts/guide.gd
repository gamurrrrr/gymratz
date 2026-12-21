class_name Guide
extends Control
## Squeak shows new players around: a speech bubble with one small job at a time,
## and an arrow that points at it. It never blocks the game, so you can ignore it.
## GameState.guide_step remembers how far you are. After the last step it's gone for good.

const STEPS: Array[String] = ["walk", "dumbbell", "rack", "coins", "upgrade", "level", "bench", "look"]
const WORDS := {
	"walk": "Hi, I'm Squeak! Drag anywhere to walk.",
	"dumbbell": "What a mess! Walk to a dumbbell.",
	"rack": "Now take it back to the rack.",
	"coins": "Members leave coins. Grab them all!",
	"upgrade": "You can afford something! Tap Upgrade.",
	"level": "Nice! More upgrades mean a higher gym level.",
	"bench": "Level 2! Try the bench press.",
	"look": "Tap your face to change your look.",
}
const BUTTONS := {"upgrade": Vector2(73, -88), "bench": Vector2(225, -88)}  # from the bottom of the screen
const FACE := Vector2(38, 72)
const WALK_FAR := 60.0
const EDGE := 40.0

var gym: Gym

var _bubble := Ui.panel(Palette.CREAM, 18, 8)
var _words := Ui.label("", 15)
var _walked := 0.0
var _last_spot := Vector2.INF
var _seen := {}  # menus you opened


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var row := Ui.row(6)
	row.add_child(Ui.icon("squeak", 58))
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.custom_minimum_size.x = 214
	_words.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(_words)
	_bubble.add_child(row)
	add_child(_bubble)
	_process(0.0)


## Main calls this when a menu opens, because opening it is the job.
func saw(menu: String) -> void:
	_seen[menu] = true


func _process(_delta: float) -> void:
	visible = GameState.guide_step < STEPS.size()
	if not visible:
		return
	if _last_spot.is_finite():
		_walked += gym.player.position.distance_to(_last_spot)
	_last_spot = gym.player.position
	if _is_done(STEPS[GameState.guide_step]):
		GameState.guide_step += 1
		Sound.play("done")
		return
	_words.text = WORDS[STEPS[GameState.guide_step]]
	# A bit higher when the arrow points at a button, so it doesn't cover the arrow.
	_bubble.position = Vector2(66, _floor_height() - (232 if STEPS[GameState.guide_step] in BUTTONS else 186))
	queue_redraw()


func _is_done(step: String) -> bool:
	var fixed_something := GameState.gym_xp > 0 or GameState.gym_level > 1
	match step:
		"walk":
			return _walked > WALK_FAR
		"dumbbell":
			return gym.player.carried > 0 or GameState.task_progress > 0 or fixed_something
		"rack":
			return gym.player.carried == 0
		"coins":
			return fixed_something or GameState.all_upgrades().any(GameState.can_buy)
		"upgrade":
			return fixed_something
		"level":
			return GameState.gym_level >= GameState.balance.bench_from_level
	return _seen.has(step)


## The spot to point at, on the screen. Null means there's nothing to point at.
func _target() -> Variant:
	match STEPS[GameState.guide_step]:
		"dumbbell":
			return _on_screen(_nearest(gym.dumbbells))
		"rack":
			return _on_screen(Gym.RACK_SPOT)
		"coins":
			return _on_screen(_nearest(get_tree().get_nodes_in_group("coins")))
		"upgrade", "bench":
			return Vector2(0, _floor_height()) + BUTTONS[STEPS[GameState.guide_step]]
		"look":
			return FACE
	return null


func _nearest(things: Array) -> Variant:
	var best: Variant = null
	for thing: Node2D in things:
		if best == null or thing.position.distance_to(gym.player.position) < best.distance_to(gym.player.position):
			best = thing.position
	return best


func _on_screen(spot: Variant) -> Variant:
	if spot == null:
		return null
	var point: Vector2 = gym.view.get_global_transform_with_canvas() * Iso.to_screen(spot) - global_position
	return point - Vector2(0, 30)


func _floor_height() -> float:
	return get_viewport_rect().size.y


# A bouncing yellow arrow. If the thing is off the screen, it points from the edge.
func _draw() -> void:
	var target: Variant = _target()
	if target == null:
		return
	var tip: Vector2 = target
	var turn := 0.0
	if target == FACE:
		turn = PI  # from below, pointing up
	elif STEPS[GameState.guide_step] not in BUTTONS:  # something in the gym, so it can be out of view
		var screen := Rect2(-global_position, get_viewport_rect().size).grow(-EDGE).grow_side(SIDE_TOP, -GymCamera.TOP_BAR)
		tip = target.clamp(screen.position, screen.end)
		if tip != target:
			turn = tip.angle_to_point(target) - PI / 2
	var bounce := absf(sin(Time.get_ticks_msec() / 200.0)) * 10.0
	draw_set_transform(tip, turn)
	var shape := PackedVector2Array([Vector2(-8, -44), Vector2(8, -44), Vector2(8, -24), Vector2(20, -24), Vector2(0, 0), Vector2(-20, -24), Vector2(-8, -24)])
	shape = Transform2D(0.0, Vector2(0, -bounce)) * shape
	draw_colored_polygon(shape, Palette.YELLOW)
	shape.append(shape[0])
	draw_polyline(shape, Palette.INK, 4.0, true)
