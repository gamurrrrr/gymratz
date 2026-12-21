class_name Squeak
extends Node2D
## Squeak the gym rat. He runs around picking up coins and takes them to the
## reception desk. With enough upgrades he bins banana peels as well.

const REACH := 12.0
const DROP_OFF := Vector2(240, 640)  # beside the reception desk
const REST_SECONDS := 1.0

var gym: Gym
var paths: PathFinder
var view := Standee.new()

var _carried := 0
var _money := 0
var _path := PackedVector2Array()
var _goal: Node2D  # the coin or peel he is running to. None means he heads for the desk
var _rest := 0.0
var _time := 0.0
var _picture := Sprite2D.new()
var _coin := Sprite2D.new()


func _ready() -> void:
	var shadow := Sprite2D.new()
	shadow.texture = preload("res://assets/icons/shadow.png")
	shadow.scale = Vector2.ONE * CharacterRig.ART_SCALE * 0.7
	view.add_child(shadow)
	_get_dressed()
	GameState.leveled_up.connect(func(_level: int) -> void: _get_dressed())
	_picture.scale = Vector2.ONE * CharacterRig.ART_SCALE
	_picture.offset.y = -_picture.texture.get_height() / 2.0 + 18.0
	view.add_child(_picture)
	_coin.texture = preload("res://assets/icons/coin.png")
	_coin.scale = Vector2.ONE * CharacterRig.ART_SCALE * 0.6
	_coin.position.y = -52
	_coin.hide()
	view.add_child(_coin)


func _physics_process(delta: float) -> void:
	_rest -= delta
	if _rest > 0.0:
		return
	if _goal and (not is_instance_valid(_goal) or _goal.is_queued_for_deletion()):
		_goal = null  # you got there first
		_path.clear()
	if _path.is_empty():
		_choose()
	_run(delta)


# At the top gym level he turns gold.
func _get_dressed() -> void:
	_picture.texture = load("res://assets/icons/%s.png" % ("squeak_gold" if GameState.is_top_level() else "squeak"))


# A little hop while he runs, and he looks the way he's going.
func _process(delta: float) -> void:
	_time += delta
	var running := not _path.is_empty() and _rest <= 0.0
	_picture.position.y = -absf(sin(_time * 14.0)) * 5.0 if running else 0.0
	_picture.rotation = sin(_time * 14.0) * 0.08 if running else 0.0
	_coin.visible = _carried > 0


func _choose() -> void:
	_goal = null
	if _carried < GameState.balance.squeak_carries:
		var jobs: Array = get_tree().get_nodes_in_group("coins").filter(func(coin: Coin) -> bool: return coin.can_be_taken())
		if GameState.owned.get("squeak", 0) >= GameState.balance.squeak_litter_upgrades:
			jobs.append_array(gym.chores.filter(func(chore: Chore) -> bool: return chore.data.id == "litter"))
		for job: Node2D in jobs:
			if _goal == null or position.distance_squared_to(job.position) < position.distance_squared_to(_goal.position):
				_goal = job
	if _goal:
		_path = paths.find(position, _goal.position)
	elif _carried > 0 or position.distance_to(DROP_OFF) > REACH:
		_path = paths.find(position, DROP_OFF)
	else:
		_rest = REST_SECONDS


func _run(delta: float) -> void:
	if _path.is_empty():
		return
	position = position.move_toward(_path[0], GameState.value_of("squeak") * delta)
	if position.distance_to(_path[0]) < 1.0:
		_path.remove_at(0)
	if _goal and position.distance_to(_goal.position) < REACH:
		_path.clear()
		if _goal is Coin:
			_money += _goal.take()
			_carried += 1
		else:
			_goal.remove()
		_goal = null
	elif _goal == null and _path.is_empty() and _carried > 0:
		GameState.coins_on_floor -= _money
		GameState.add_coins(_money)
		Sound.play("squeak")
		gym.view.shout(position, 60, "+$%d" % _money, Palette.YELLOW)
		_money = 0
		_carried = 0
		_rest = REST_SECONDS
