class_name DailyTaskData
extends Resource
## One kind of daily task. Three are picked each day. Files are in data/daily_tasks/.

## What to count. Scripts report it with GameState.count_for_tasks("...").
@export var id := ""
## Put %d where the number goes.
@export var words := ""
@export var icon: Texture2D
@export var goal := 1
@export var from_gym_level := 3
## Coins are multiplied by your gym level.
@export var coins := 50
@export var gems := 1
