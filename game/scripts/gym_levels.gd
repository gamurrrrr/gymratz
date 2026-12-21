class_name GymLevels
extends Resource
## What each gym level is like. Every list has 10 entries: level 1 first, level 10 last.
## The numbers live in data/gym_levels.tres.

@export var names := PackedStringArray()
## Gym XP needed to reach the next level. There is none for level 10 (the last one).
@export var xp_to_next := PackedInt32Array()
## How many members fit inside, before Treadmill upgrades.
@export var capacity := PackedInt32Array()
@export var seconds_between_visitors := PackedFloat32Array()
## Presents for reaching this level.
@export var gem_reward := PackedInt32Array()
## Free scoops of every supplement you get for reaching this level.
@export var scoop_reward := PackedInt32Array()


func last_level() -> int:
	return names.size()
