class_name SupplementData
extends Resource
## A supplement: a temporary cartoon power-up. One file each in data/supplements/.

enum Effect { WALK_SPEED, COIN_PAY, FRESH, CALM }

@export var id := ""
@export var display_name := ""
@export var flavour := ""
@export var description := ""
## The gym level where you get your first scoops.
@export var from_gym_level := 3
@export var icon: Texture2D
@export var effect := Effect.WALK_SPEED
## Multiplies the thing it boosts. 1.5 means 50% more.
@export var strength := 1.0
@export var duration_seconds := 60.0
## Pops up over your head when you take a scoop.
@export var cheer := ""
