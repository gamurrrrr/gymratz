class_name ProblemQuirk
extends Quirk
## A quirk that causes a real problem: a red "!" that you solve with a minigame.
## If you fail, you can try again a little later.

var _active := false
var _retry_left := 0.0
var _alert := AlertBubble.new()


func _ready() -> void:
	_alert.position = Vector2(0, -108)
	add_child(_alert)
	hide()


func start(where: Station) -> void:
	_active = true
	_retry_left = 0.0
	station = where
	gym.start_problem(self)
	show()


func stop() -> void:
	_active = false
	hide()
	gym.end_problem()


func wants_help() -> bool:
	return _active and _retry_left <= 0.0


func helped(won: bool) -> void:
	if won:
		GameState.befriend(member.data)
		GameState.count_for_tasks("problem")
		GameState.happiness = minf(100.0, GameState.happiness + GameState.balance.solved_happiness)
		solved()
	else:
		_retry_left = GameState.balance.retry_seconds
		failed()


## What happens when you win or lose the minigame.
func solved() -> void:
	pass


func failed() -> void:
	pass


## Is the reason for the problem still there? Checked all the time.
func still_happening() -> bool:
	return station.is_using(member)


func say(words: String, seconds := 1.5) -> void:
	PopText.show_at(member.view, Vector2(0, -128), words, Color.WHITE, 14, seconds)


func _physics_process(delta: float) -> void:
	if not _active:
		return
	if not still_happening():
		stop()
		return
	_retry_left -= delta
	_alert.visible = wants_help()


func _exit_tree() -> void:
	if _active and gym:
		_active = false
		gym.end_problem()
