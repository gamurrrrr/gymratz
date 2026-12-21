class_name ChadQuirk
extends Quirk
## Chad grunts, and leaves a mountain of plates on the bench. Nobody can use it
## until you strip them off. On his PR Day he goes for a record and everyone cheers.

var _pr_day := false


func started_using(where: Station) -> void:
	if where.item.id != "bench":
		return
	_pr_day = always or (GameState.gym_level >= GameState.balance.pr_day_from_level and randf() < GameState.balance.pr_day_chance)
	if _pr_day:
		gym.view.shout(member.position, 150, "CHAD'S PR DAY!", Palette.YELLOW, 26, 2.0)
		Sound.play("alert")
	else:
		PopText.show_at(member.view, Vector2(0, -112), "GRRAH!", Palette.ORANGE, 20, 0.8)


func finished_using(where: Station) -> void:
	if where.item.id != "bench":
		return
	if _pr_day:
		_finish_pr_day(where)
	if randf() >= GameState.balance.plates_chance:
		return
	var plates := gym.add_chore("plates", where.item.spots[0], where)
	if plates:
		plates.finished.connect(GameState.befriend.bind(member.data))


# He needs a better bench than the rusty one.
func _finish_pr_day(where: Station) -> void:
	_pr_day = false
	if where.level() < 2:
		gym.view.shout(member.position, 130, "This bench is too wobbly, bro", Color.WHITE, 16, 1.5)
		return
	var balance := GameState.balance
	Sound.play("level_up")
	gym.view.shout(member.position, 150, "NEW PR! %s!" % Ui.weight(180), Palette.LIME, 28, 2.0)
	for fan in gym.members:
		if fan != member and not fan.going_home:
			fan.cheer_up_quietly()
			PopText.show_at(fan.view, Vector2(0, -106), ["Woo!", "Yeah Chad!", "Beast!"].pick_random(), Palette.YELLOW, 14, 0.8)
	GameState.happiness = minf(100.0, GameState.happiness + balance.pr_day_happiness)
	gym.drop_coins(balance.pr_day_coins * GameState.gym_level, member.position)
