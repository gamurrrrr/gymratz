class_name ChadQuirk
extends Quirk
## Chad grunts, and leaves a mountain of plates on the bench. Nobody can use it
## until you strip them off.

func started_using(where: Station) -> void:
	if where.item.id == "bench":
		PopText.show_at(member.view, Vector2(0, -112), "GRRAH!", Palette.ORANGE, 20, 0.8)


func finished_using(where: Station) -> void:
	if where.item.id != "bench" or randf() >= GameState.balance.plates_chance:
		return
	var plates := gym.add_chore("plates", where.item.spots[0], where)
	if plates:
		plates.finished.connect(GameState.befriend.bind(member.data))
