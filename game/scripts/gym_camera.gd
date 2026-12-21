class_name GymCamera
extends Camera2D
## Follows you around the gym. It stops at the edges of the room, and stays in the
## middle when the whole room fits on the screen.

const ROOM := Rect2(-526, -58, 724, 572)
const MARGIN := 16.0
const TOP_BAR := 112.0  # the money and buttons cover this much of the screen
const BOTTOM_BAR := 92.0
const SPEED := 6.0

var _you: Standee


func _init(you: Standee) -> void:
	_you = you
	process_priority = 1  # after everyone has moved


func _ready() -> void:
	position = _goal()
	reset_smoothing()


func _process(delta: float) -> void:
	position = position.lerp(_goal(), 1.0 - exp(-SPEED * delta))


func _goal() -> Vector2:
	var free_space := get_viewport_rect().size - Vector2(0, TOP_BAR + BOTTOM_BAR)
	# Zoom in a bit when there is room to spare, e.g. on tall phones.
	zoom = Vector2.ONE * clampf(free_space.y / (ROOM.size.y + MARGIN * 2), 1.0, 1.4)
	var half := free_space / zoom / 2
	var goal := Vector2.ZERO
	for axis in 2:
		var low := ROOM.position[axis] - MARGIN + half[axis]
		var high := ROOM.end[axis] + MARGIN - half[axis]
		goal[axis] = ROOM.get_center()[axis] if low > high else clampf(_you.position[axis], low, high)
	goal.y -= (TOP_BAR - BOTTOM_BAR) / 2 / zoom.y
	return goal
