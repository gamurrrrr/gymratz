class_name Balance
extends Resource
## The numbers we tune during playtests live in data/balance.tres.
## Change a number there and the game changes. No code edits needed.
## (Prices and pay are in data/equipment/, and level-ups in data/gym_levels.tres.)

@export_group("Player")
@export var walk_speed := 150.0
@export var carry_limit := 2
@export var coin_magnet_radius := 60.0

@export_group("Members")
@export var member_walk_speed := 75.0
@export var max_workouts_per_visit := 3
@export_range(0.0, 1.0) var drink_chance := 0.35
## How often the next visitor is a regular (like Milo) instead of a walk-in.
@export_range(0.0, 1.0) var regular_chance := 0.35
## How much more likely someone picks their favourite equipment. 1 means no more likely.
@export var favourite_weight := 5.0
## Nobody joins a queue that already has this many people.
@export var longest_queue := 3

@export_group("Happiness (0 to 100)")
@export var starting_happiness := 75.0
## Points lost for each dumbbell on the floor, and each person waiting in a queue.
@export var dumbbell_unhappiness := 5.0
@export var queue_unhappiness := 3.0
## Points lost straight away when someone gives up waiting and walks out.
@export var walk_out_unhappiness := 4.0
@export var happy_from := 80.0
@export var happy_pay := 1.25
@export var unhappy_below := 40.0
@export var unhappy_pay := 0.7

@export_group("Coins")
@export var coins_per_workout := 4
## When the floor is this full, new money is added to coins already lying there.
@export var max_coins_on_floor := 40

@export_group("Dumbbell task")
@export var max_dumbbells_on_floor := 3
@export var starting_dumbbells := 2
@export var task_dumbbells := 3
@export var task_reward := 50
@export var task_xp := 2

@export_group("Supplements")
## A boost can be stacked up to this many seconds.
@export var boost_time_limit := 1800.0

@export_group("Member problems")
## A calm break after each problem, so the game stays fun and not stressful.
@export var seconds_between_problems := 90.0
## How long Bianca films on the hip-thrust machine if nobody stops her.
@export var hog_seconds := 120.0
@export_range(0.0, 1.0) var hog_chance := 1.0
## The same chance once the Content Corner (hip-thrust level 3) is built.
@export_range(0.0, 1.0) var hog_chance_with_corner := 0.25
## How much more people want the machine while she's on it, so a queue piles up.
@export var hog_popularity := 6.0
## Extra happiness points lost for each person stuck behind her.
@export var hog_queue_unhappiness := 4.0
## After a failed minigame, how long before you can try again.
@export var retry_seconds := 10.0
## Her tip for a perfect video: this many times a normal hip-thrust workout.
@export var wrap_up_tip := 4.0
@export var solved_happiness := 10.0
