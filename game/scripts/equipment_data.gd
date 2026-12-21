class_name EquipmentData
extends Resource
## One piece of gym equipment. Each file in data/equipment/ is one of these.

@export var id := ""
@export var display_name := ""
## The gym level that unlocks it. Locked items show as a dashed "coming soon" box.
@export var unlock_level := 1
## Where it stands on the 450 x 800 floor plan (same spots as the approved mockup).
@export var area := Rect2()
@export var texture: Texture2D
## The part you bump into. Leave the size at zero for things you can walk over.
@export var solid := Rect2()
## Flat things (mats, mirrors) are always drawn behind people.
@export var is_flat := false
