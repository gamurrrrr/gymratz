class_name Balance
extends Resource
## Every number we tune during playtests lives in data/balance.tres.
## Change a number there and the game changes. No code edits needed.

@export_group("Player")
@export var walk_speed := 150.0
@export var carry_limit := 2
@export var coin_magnet_radius := 60.0

@export_group("Members")
@export var member_walk_speed := 75.0
@export var workout_seconds := 5.0
@export var visit_gap_seconds := 4.0
@export var entry_fee := 5
@export var coins_per_workout := 4
@export var coin_value := 10
@export_range(0.0, 1.0) var drop_dumbbell_chance := 0.75

@export_group("Dumbbell task")
@export var max_dumbbells_on_floor := 3
@export var starting_dumbbells := 2
@export var task_dumbbells := 3
@export var task_reward := 50
