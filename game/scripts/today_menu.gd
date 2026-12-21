class_name TodayMenu
extends GameMenu
## Something new every day: a login present, three tasks, and a chest for doing them all.

func _init() -> void:
	super("TODAY")


func build_list() -> void:
	var balance := GameState.balance
	var ready := GameState.is_login_ready()
	var day := (GameState.login_day - (0 if ready else 1)) % balance.login_coins.size()
	add_card(preload("res://assets/icons/gift.png"), "Day %d present" % (day + 1), _login_words(day) if ready else "Come back tomorrow for the next one.",
		_claim_button(ready, not ready, GameState.claim_login))

	var tasks := GameState.todays_tasks()
	if tasks.is_empty():
		_hint("Daily tasks start at gym level %d." % balance.tasks_from_level)
		return
	for task in tasks:
		var done := mini(GameState.task_counts.get(task.id, 0), task.goal)
		add_card(task.icon, task.words % task.goal, "%d of %d done\n+$%s and +%d %s" % [
			done, task.goal, Ui.number(task.coins * GameState.gym_level), task.gems, "gem" if task.gems == 1 else "gems"],
			_claim_button(GameState.is_task_ready(task), task.id in GameState.tasks_claimed, GameState.claim_task.bind(task)))
	add_card(preload("res://assets/icons/gift.png"), "Bonus chest", "Finish all three tasks.\n+%d gems and a scoop of each supplement" % balance.chest_gems,
		_claim_button(GameState.is_chest_ready(), "chest" in GameState.tasks_claimed, GameState.claim_chest))
	_hint("New tasks and %d new bench press tries arrive every day." % balance.bench_tries_per_day)


func _login_words(day: int) -> String:
	var balance := GameState.balance
	var parts := PackedStringArray()
	if balance.login_coins[day]:
		parts.append("+$%s" % Ui.number(balance.login_coins[day] * GameState.gym_level))
	if balance.login_gems[day]:
		parts.append("+%d gems" % balance.login_gems[day])
	if balance.login_scoops[day] and GameState.gym_level >= GameState.supplements_level():
		parts.append("+%d of each supplement" % balance.login_scoops[day])
	return "\n".join(parts)


func _claim_button(ready: bool, finished: bool, claim: Callable) -> Button:
	var button := Ui.button("Done!" if finished else ("Claim" if ready else "Not yet"), Palette.GREEN if ready else Palette.GREY, 16)
	button.disabled = not ready
	button.pressed.connect(func() -> void:
		Sound.play("win")
		claim.call())
	return button


func _hint(words: String) -> void:
	var hint := Ui.panel(Palette.CREAM, 18, 12)
	hint.add_child(_wrapped(words, 13, Palette.INK))
	list.add_child(hint)
