class_name EquipmentData
extends UpgradeData
## One piece of gym equipment. Each file in data/equipment/ is one of these.
## Lists like "pay" hold one number for each upgrade level (1, 2, 3, 4).

enum Kind { WORKOUT, CHECK_IN, DRINK, DECOR }

@export_group("Equipment")
@export var kind := Kind.WORKOUT
@export var level_names := PackedStringArray()
## The gym level that unlocks it. Locked items show as a dashed "coming soon" box.
@export var unlock_level := 1
## Needs fixing before anyone can use it for the first time.
@export var starts_broken := false
## Coins from one use, before any bonuses.
@export var pay := PackedInt32Array()
## How long one use takes.
@export var seconds := PackedFloat32Array()

@export_group("Where it is")
## Where it stands on the 450 x 800 floor plan (see Iso for how that becomes the diagonal picture).
@export var area := Rect2()
## The part you bump into. Leave the size at zero for things you can walk over.
## If the gap to a side wall is too thin to walk through, stretch this over the gap.
@export var solid := Rect2()

@export_group("How members use it")
## Where people stand to use it, and how many of those spots are open at each level.
@export var spots := PackedVector2Array()
@export var slots := PackedInt32Array()
## The queue starts here, and each next person stands one step further.
@export var queue_start := Vector2()
@export var queue_step := Vector2()
@export var pose := CharacterRig.Pose.IDLE
## The icon they hold, for example "barbell". Can be empty.
@export var prop := ""


func picture(level: int) -> Texture2D:
	return GymView.picture("%s_%d_menu" % [id, level])


func name_at(level: int) -> String:
	return level_names[level - 1] if level_names else display_name


func next_perk(level: int) -> String:
	var parts := PackedStringArray()
	if pay:
		parts.append("Pays $%d (now $%d)" % [pay[level], pay[level - 1]])
	if perks[level - 1]:
		parts.append(perks[level - 1])
	return "\n".join(parts)
