class_name Quirk
extends Node2D
## The base for a regular's special behaviour. Each regular's quirk is a small
## script in scripts/quirks/, so the normal member routine stays simple.
## It is attached to the member's picture, so anything it shows moves with them.

var member: Member
var gym: Gym
var station: Station  # where the problem is happening


## Called each time they start using a piece of equipment.
func started_using(_station: Station) -> void:
	pass


## Called each time they finish, just before the next person gets a turn.
func finished_using(_station: Station) -> void:
	pass


## True while the player can walk up and help.
func wants_help() -> bool:
	return false


## The minigame is over. Were they helped?
func helped(_won: bool) -> void:
	pass
