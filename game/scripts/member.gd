class_name Member
extends Node2D
## A gym member. For now Milo follows one simple list of stops. In the prototype
## phase this grows into the full routine from the game design (queues, moods...).

signal paid(amount: int, where: Vector2)
signal finished_workout(where: Vector2)
signal left_dumbbell(where: Vector2)

const DOOR := Vector2(225, 760)
const STOPS := [
	{"to": Vector2(225, 600), "do": "pay"},
	{"to": Vector2(100, 326), "do": "workout"},
	{"to": Vector2(180, 322), "do": "maybe_drop"},
	{"to": Vector2(225, 206), "do": "look"},
	{"to": Vector2(225, 600), "do": "nothing"},
	{"to": DOOR, "do": "leave"},
]

var _rig := CharacterRig.create("milo", 0.58)


func _ready() -> void:
	add_child(_rig)
	_visit_forever()


func _visit_forever() -> void:
	var balance := GameState.balance
	while true:
		position = DOOR
		show()
		for stop: Dictionary in STOPS:
			await _walk_to(stop.to)
			match stop.do:
				"pay":
					paid.emit(balance.entry_fee, position)
					await _wait(0.6)
				"workout":
					_rig.pose = CharacterRig.Pose.WORKOUT
					await _wait(balance.workout_seconds)
					finished_workout.emit(position)
				"maybe_drop":
					if randf() < balance.drop_dumbbell_chance:
						left_dumbbell.emit(position)
				"look":
					await _wait(1.5)
				"leave":
					hide()
					await _wait(balance.visit_gap_seconds)


func _walk_to(target: Vector2) -> void:
	_rig.pose = CharacterRig.Pose.WALK
	var walk := create_tween()
	walk.tween_property(self, "position", target, position.distance_to(target) / GameState.balance.member_walk_speed)
	await walk.finished
	_rig.pose = CharacterRig.Pose.IDLE


# A tween belongs to this member, so it pauses and disappears together with it.
func _wait(seconds: float) -> void:
	var pause := create_tween()
	pause.tween_interval(seconds)
	await pause.finished
