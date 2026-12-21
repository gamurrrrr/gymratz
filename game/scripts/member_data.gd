class_name MemberData
extends Resource
## Who a gym member is. One file per person in data/members/.
## "walk_in" is shared by all the everyday members, who pick a random look.

@export var id := ""
@export var display_name := ""
@export var is_regular := true
@export var arrives_at_level := 1
## Folder names in assets/characters/. One is picked at random for each visit.
@export var looks := PackedStringArray()
## Their looks are stages instead: they change as you help them (Milo).
@export var grows_up := false
## For the Members page: who they are, and the trouble they cause.
@export var bio := ""
@export var habit := ""
## The equipment they like best (its id).
@export var favourite := ""
## What they say when they walk in.
@export var hello := ""
## Nice things they say to other members now and then, which cheers those up.
@export var kind_words := PackedStringArray()
## How long they wait in a queue before giving up.
@export var patience_seconds := 25.0
## Multiplies what they pay. 1.25 means 25% more.
@export var pay_bonus := 1.0
## Their special behaviour: a script from scripts/quirks/. Empty means none.
@export var quirk: GDScript
