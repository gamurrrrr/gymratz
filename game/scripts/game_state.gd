extends Node
## The game's memory: how much money you have, your gym level, your current task.
## Any script can read it by writing "GameState.coins" and so on.

signal changed
signal task_completed(reward: int)

const LEVEL_NAMES := ["Abandoned Garage"]

var balance: Balance = preload("res://data/balance.tres")
var coins := 0
var gems := 0
var gym_level := 1
var task_progress := 0


func gym_level_name() -> String:
	return LEVEL_NAMES[mini(gym_level, LEVEL_NAMES.size()) - 1]


func add_coins(amount: int) -> void:
	coins += amount
	changed.emit()


func add_gems(amount: int) -> void:
	gems += amount
	changed.emit()


func dumbbells_returned(count: int) -> void:
	task_progress += count
	while task_progress >= balance.task_dumbbells:
		task_progress -= balance.task_dumbbells
		coins += balance.task_reward
		task_completed.emit(balance.task_reward)
	changed.emit()


func reset() -> void:
	coins = 0
	gems = 0
	gym_level = 1
	task_progress = 0
	changed.emit()
