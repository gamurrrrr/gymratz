class_name SuppsMenu
extends GameMenu
## The Supp Shelf: take a scoop to start a power-up for a few minutes.

func _init() -> void:
	super("SUPPS")


func build_list() -> void:
	for supplement in GameState.supplements:
		var small_print := "%s\n%s for %d minutes\nScoops left: %d" % [
			supplement.flavour, supplement.description, roundi(supplement.duration_seconds / 60.0), GameState.scoops_of(supplement)]
		var left := GameState.seconds_left(supplement)
		if left > 0.0:
			small_print += "\nWorking now: %s left" % Ui.clock(left)
		add_card(supplement.icon, supplement.display_name, small_print, _scoop_button(supplement))
	var hint := Ui.panel(Palette.CREAM, 18, 12)
	hint.add_child(_wrapped("Every gym level gives you more scoops. You can use both boosts at once. Timers stop while a menu is open or the game is closed.", 13, Palette.INK))
	list.add_child(hint)


func _scoop_button(supplement: SupplementData) -> Button:
	var words := "Take a\nscoop"
	if GameState.scoops_of(supplement) == 0:
		words = "None left"
	elif not GameState.can_take(supplement):
		words = "Timer full"
	var button := Ui.button(words, Palette.HOT_PINK, 14)
	button.disabled = not GameState.can_take(supplement)
	button.pressed.connect(func() -> void: GameState.take_scoop(supplement))
	return button
