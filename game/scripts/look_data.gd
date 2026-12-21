class_name LookData
extends Resource
## Something you can wear: a skin tone, a hairstyle or an outfit. Files are in
## data/looks/, and the pictures come from WARDROBE in tools/art/cast.js.

enum Kind { SKIN, HAIR, OUTFIT }

@export var kind := Kind.HAIR
@export var id := ""
@export var display_name := ""
## Lower numbers come first on the page.
@export var order := 0

## How you get it. With nothing filled in, it's free.
@export_group("How to get it")
@export var coins := 0
@export var gems := 0
## Become best gym buddies (4 hearts) with this regular.
@export var friend := ""
@export var strength_level := 0
