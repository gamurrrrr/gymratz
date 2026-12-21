class_name MiloQuirk
extends Quirk
## Milo is new and gets confused by the equipment. Stand next to him to show him
## how it works. The more you help him, the less help he needs.

const LINES := ["Which end is up?", "Do I sit on this?", "Is it on?", "How heavy is a lot?"]
const GROWN_UP := ["", "Milo is a regular now!", "LEGEND MILO!"]
const CONFUSED_SECONDS := 18.0

var _question: Chore


func started_using(where: Station) -> void:
	if where.item.kind != EquipmentData.Kind.WORKOUT or randf() >= GameState.balance.milo_help_chance[GameState.milo_stage()]:
		return
	_question = gym.add_chore("help", member.position)
	if _question == null:
		return
	_question.following = member
	_question.finished.connect(func() -> void:
		var stage := GameState.milo_stage()
		GameState.befriend(member.data)
		if GameState.milo_stage() > stage:  # you see his new look on his next visit
			Sound.play("level_up")
			gym.view.shout(member.position, 150, GROWN_UP[GameState.milo_stage()], Palette.YELLOW, 24, 2.0)
		member.start_over())
	member.hog(CONFUSED_SECONDS, CharacterRig.Pose.IDLE)
	PopText.show_at(member.view, Vector2(0, -145), LINES.pick_random(), Color.WHITE, 14, 1.5)


func finished_using(_where: Station) -> void:
	if not is_instance_valid(_question) or _question.is_queued_for_deletion():
		return
	# Nobody helped, so it all gets too much for him today.
	_question.remove()
	member.workouts_left = 0
	GameState.happiness = maxf(0.0, GameState.happiness - GameState.balance.milo_unhelped_unhappiness)
	PopText.show_at(member.view, Vector2(0, -112), "Maybe tomorrow...", Color.WHITE, 14, 1.0)


func _exit_tree() -> void:
	if is_instance_valid(_question):
		_question.remove()
