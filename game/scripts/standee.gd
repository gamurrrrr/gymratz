class_name Standee
extends Node2D
## What you see of someone (or something) on the gym floor, like a cardboard
## cut-out. The real one, the "actor", moves on the flat floor plan. This follows
## it on the diagonal picture, and disappears together with it.

const LEAN := 0.07  # people tip a little towards where they are going

var actor: Node2D
var rig: CharacterRig


func follow(who: Node2D) -> void:
	actor = who
	actor.tree_exiting.connect(queue_free)
	position = Iso.to_screen(actor.position)


func _process(delta: float) -> void:
	var spot := Iso.to_screen(actor.position)
	if rig:
		var going := signf(spot.x - position.x) if absf(spot.x - position.x) > 0.05 else 0.0
		rig.rotation = move_toward(rig.rotation, going * LEAN, delta * 0.6)
	position = spot
