class_name KaiQuirk
extends ProblemQuirk
## Kai poses at the mirror for ages, until you photobomb him (the "Photobomb!"
## minigame). He also smudges the glass. When he leaves he posts a selfie: in a
## clean gym that brings a crowd, in a dirty gym it scares people away.

const MACHINE := "mirror"


func started_using(where: Station) -> void:
	if where.item.id != MACHINE or not gym.can_start_problem():
		return
	if always or randf() < GameState.balance.selfie_chance:
		member.hog(GameState.balance.selfie_seconds)
		start(where)
		say("Hold on, the light is perfect.")


func finished_using(where: Station) -> void:
	if where.item.id == MACHINE and randf() < GameState.balance.smudge_chance:
		gym.add_chore("smudge", where.item.spots[0], where)


func solved() -> void:
	for waiting in station.queue:
		waiting.cheer_up()
	gym.view.shout(member.position, 116, "Bro, you're hilarious!", Palette.YELLOW, 18, 1.0)
	stop()
	member.go_home()


func failed() -> void:
	say("Wait, one more!", 1.0)


## Called when he goes home.
func leaving() -> void:
	if GameState.cleanliness >= GameState.balance.viral_from_clean:
		gym.invite_visitors(randi_range(3, 5))
		say("My post went viral!", 2.0)
	elif GameState.cleanliness < GameState.balance.bad_post_below_clean:
		gym.scare_visitors(GameState.balance.bad_post_seconds)
		say("I posted your dirty gym...", 2.0)
