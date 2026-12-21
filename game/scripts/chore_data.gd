class_name ChoreData
extends Resource
## A little job you do by standing next to it. One file per job in data/chores/.

@export var id := ""
## Shows in the bubble above it. Empty means no bubble.
@export var icon: Texture2D
## What lies on the floor, like a banana peel. Can be empty.
@export var floor_picture: Texture2D
@export var done_text := ""
@export var from_gym_level := 1
## How long you stand there.
@export var seconds := 1.5
## Nobody can use the machine until it's done.
@export var blocks_machine := false
## Points off cleanliness, and straight off happiness, while it's there.
## Below zero makes people happier (cookies!).
@export var dirt := 0.0
@export var unhappiness := 0.0
## Coins for doing it, times your gym level.
@export var reward := 3
