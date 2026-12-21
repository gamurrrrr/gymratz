class_name UpgradeData
extends Resource
## Something you can buy in the Upgrades menu. Files in data/gym_upgrades/ are
## these, and every piece of equipment is one too (with extra details added).

@export var id := ""
@export var display_name := ""
@export var icon: Texture2D
## The level you own before buying anything: 1 for equipment, 0 for extras like Sneakers.
@export var first_level := 1

@export_group("Each step up (one entry per upgrade)")
@export var costs := PackedInt32Array()
@export var needs_gym_level := PackedInt32Array()
@export var xp := PackedInt32Array()
## Short words about what gets better. Leave empty if it only pays more.
@export var perks := PackedStringArray()

@export_group("Each level (one entry per level you can own)")
## The special number this item controls, like walking speed or extra happiness.
@export var values := PackedFloat32Array()


func max_level() -> int:
	return first_level + costs.size()


func value_at(level: int) -> float:
	return values[level - first_level] if values else 0.0


## The picture and name to show for a level.
func picture(_level: int) -> Texture2D:
	return icon


func name_at(_level: int) -> String:
	return display_name


## One line telling the player what buying the next level does.
func next_perk(level: int) -> String:
	return perks[level - first_level]
