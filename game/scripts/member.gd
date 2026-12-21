class_name Member
extends Node2D
## Someone visiting your gym: they check in, work out a few times, maybe have a
## drink, and go home. If a queue takes too long they walk out.
## The gym decides where they go next, and the Station decides who waits.

signal finished(station: Station)
signal gave_up
signal went_home

enum Doing { WALKING, WAITING, USING }

const DOOR := Vector2(225, 780)
const SIZE := 0.58

var data: MemberData
var look := ""
var paths: PathFinder
var station: Station
var workouts_left := 1
var going_home := false

var _doing := Doing.WALKING
var _path := PackedVector2Array()
var _time_left := 0.0
var _patience := 1.0  # 1 is fully patient, 0 is fed up
var _rig: CharacterRig
var _mood := MoodBubble.new()


static func create(who: MemberData, appearance: String, path_finder: PathFinder) -> Member:
	var member := Member.new()
	member.data = who
	member.look = appearance
	member.paths = path_finder
	member.position = DOOR
	member.workouts_left = randi_range(1, GameState.balance.max_workouts_per_visit)
	return member


func _ready() -> void:
	_rig = CharacterRig.create(look, SIZE)
	add_child(_rig)
	_mood.position = Vector2(0, -84)
	add_child(_mood)
	if data.is_regular:
		var tag := Ui.label(data.display_name, 10, Color.WHITE, true)
		add_child(tag)
		tag.reset_size()
		tag.position = Vector2(-tag.size.x / 2, 2)
	if data.hello:
		PopText.show_at(self, Vector2(0, -96), data.hello, Color.WHITE, 14, 2.0)


func go_to(target: Vector2) -> void:
	if _path and _path[-1] == target:
		return
	_path = paths.find(position, target)
	_doing = Doing.WALKING
	_rig.pose = CharacterRig.Pose.WALK


func go_home() -> void:
	going_home = true
	if station:
		station.leave(self)
	_mood.hide()
	go_to(DOOR)


## Called when new equipment appears, in case it landed in the way.
func find_new_path() -> void:
	if _doing == Doing.WALKING:
		_path = paths.find(position, _path[-1])


func _physics_process(delta: float) -> void:
	match _doing:
		Doing.WALKING:
			_walk(delta)
		Doing.WAITING:
			_patience -= delta / data.patience_seconds
			_mood.show_patience(_patience)
			if _patience <= 0.0:
				gave_up.emit()
				go_home()
		Doing.USING:
			_time_left -= delta
			if _time_left <= 0.0:
				_rig.hold("")
				_rig.pose = CharacterRig.Pose.IDLE
				var used := station
				used.leave(self)
				finished.emit(used)


func _walk(delta: float) -> void:
	var step := GameState.balance.member_walk_speed * delta
	while _path and step > 0.0:
		var distance := position.distance_to(_path[0])
		position = position.move_toward(_path[0], step)
		step -= distance
		if step >= 0.0 and _path.size() > 1:
			_path.remove_at(0)
		elif step >= 0.0:
			_arrive()
			return


func _arrive() -> void:
	_rig.pose = CharacterRig.Pose.IDLE
	if going_home:
		went_home.emit()
		queue_free()
	elif station.is_using(self):
		_doing = Doing.USING
		_patience = 1.0
		_mood.hide()
		_time_left = station.item.seconds[station.level() - 1]
		_rig.pose = station.item.pose
		_rig.hold(station.item.prop)
	else:
		_doing = Doing.WAITING
