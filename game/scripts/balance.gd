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
## Points lost for each person waiting in a queue.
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

@export_group("Cleaning and repairs")
## The most jobs waiting at once, so it stays fun and not stressful.
@export var most_chores := 4
## The chance of each after one workout. Machines break less the better they are.
@export_range(0.0, 1.0) var sweat_chance := 0.08
@export var break_chance := PackedFloat32Array([0.06, 0.04, 0.02, 0.01])
@export_range(0.0, 1.0) var chalk_chance := 0.2
## The chance that someone drops a banana peel on their way out.
@export_range(0.0, 1.0) var litter_chance := 0.12
## Drinks before the cooler is empty, for each cooler level.
@export var drinks_per_refill := PackedInt32Array([8, 12, 18, 26])
## Points off cleanliness for each dumbbell on the floor.
@export var dumbbell_dirt := 6.0
## How much a dirty gym spoils the mood: a gym that is 0% clean loses this much happiness.
@export var dirty_unhappiness := 40.0

@export_group("Milo, Chad and Jade")
@export_range(0.0, 1.0) var plates_chance := 0.6
@export_range(0.0, 1.0) var planner_chance := 0.5
@export var planner_seconds := 30.0
## Milo needs help less and less often: at the start, after 10 helps and after 30.
@export var milo_help_chance := PackedFloat32Array([0.6, 0.3, 0.0])
@export var milo_growth := PackedInt32Array([10, 30])
## ...and the gym level he needs for that.
@export var milo_growth_levels := PackedInt32Array([1, 8])
@export var milo_unhelped_unhappiness := 4.0

## On his PR Day Chad goes for a record while everyone cheers.
@export var pr_day_from_level := 7
@export_range(0.0, 1.0) var pr_day_chance := 0.12
## The coins everyone throws: this times your gym level.
@export var pr_day_coins := 60
@export var pr_day_happiness := 8.0

## Regulars say something nice to someone near them, about this often.
@export var seconds_between_kind_words := 14.0
@export var kind_words_happiness := 1.5

@export_group("Every day")
@export var tasks_from_level := 3
@export var tasks_per_day := 3
## A bonus for finishing all of today's tasks.
@export var chest_gems := 5
## The 7 login presents. Coins are multiplied by your gym level.
@export var login_coins := PackedInt32Array([100, 150, 0, 250, 200, 400, 0])
@export var login_gems := PackedInt32Array([0, 0, 5, 0, 0, 0, 20])
@export var login_scoops := PackedInt32Array([0, 1, 0, 0, 2, 0, 0])
## Coins per minute while you're away, for each gym level.
@export var away_coins_per_minute := PackedInt32Array([5, 10, 20, 40, 60, 100, 150, 220, 300, 350])
@export var away_minutes_limit := 120
## Shorter breaks than this don't count.
@export var away_minutes_from := 3
## The price of one scoop when you have run out.
@export var scoop_gems := 8

@export_group("Bench press")
@export var bench_from_level := 2
@export var bench_tries_per_day := 5
@export var first_bench_weight := 40
@export var weight_step := 5
## How far above your record you may try.
@export var most_above_record := 10
## A weight feels easy up to this much, and each strength level adds some more.
@export var easy_weight := 40.0
@export var easy_weight_per_level := 6.0
## Coins for a lift: this times the weight times your gym level.
@export var lift_pay := 0.6
@export var bench_upgrade_bonus := 0.15
## Strength points for the first level. Each next level needs this many more.
@export var strength_step := 12
@export var strength_levels := 30
## A Protein Shake makes the green this much bigger.
@export var shake_zone := 1.2
@export var strength_titles := PackedStringArray(["Noodle Arms", "Pump Rookie", "Rep Machine", "Bench Boss", "Plate Crusher", "Iron Legend"])
## Passing every 20 kg for the first time gives gems.
@export var milestone_kg := 20
@export var milestone_gems := 5

@export_group("Kai and Nana Dot")
@export_range(0.0, 1.0) var selfie_chance := 0.6
@export var selfie_seconds := 90.0
@export_range(0.0, 1.0) var smudge_chance := 0.4
## His selfie brings a crowd if the gym is at least this clean...
@export var viral_from_clean := 70.0
## ...and scares people away for a while if it's dirtier than this.
@export var bad_post_below_clean := 40.0
@export var bad_post_seconds := 60.0
## How long Nana stares before the other person runs away.
@export var stare_seconds := 25.0
@export_range(0.0, 1.0) var gem_tip_chance := 0.25
## Her cookies: how often she brings them, and how long they last.
@export_range(0.0, 1.0) var cookie_chance := 0.6
@export var cookie_seconds := 40.0

@export_group("Friendship")
## How many times you help a regular to get 2, 3 and 4 hearts, and the gems for each.
@export var hearts_need := PackedInt32Array([3, 10, 25])
@export var heart_gems := PackedInt32Array([5, 10, 20])
## Every extra heart makes them pay this much more.
@export var heart_pay := 0.1

@export_group("Squeak")
@export var squeak_from_level := 4
@export var squeak_carries := 6
## With this many Squeak upgrades he picks up litter too.
@export var squeak_litter_upgrades := 2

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
