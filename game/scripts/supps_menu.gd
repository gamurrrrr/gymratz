class_name SuppsMenu
extends GameMenu
## The Supp Shelf: take a scoop to start a power-up for a few minutes.

func _init() -> void:
	super("SUPPS")


func build_list() -> void:
	for supplement in GameState.supplements:
		if not GameState.is_supplement_open(supplement):
			var locked := Ui.button("Gym Lv %d" % supplement.from_gym_level, Palette.GREY, 14)
			locked.disabled = true
			add_card(supplement.icon, supplement.display_name, supplement.description, locked)
			continue
		var small_print := "%s\n%s%s\nScoops left: %d" % [supplement.flavour, supplement.description,
			"" if supplement.uses else " for %d minutes" % roundi(supplement.duration_seconds / 60.0), GameState.scoops_of(supplement)]
		var left := GameState.boost_left(supplement)
		if left > 0.0:
			small_print += "\nWorking now: %s left" % ("%d" % roundi(left) if supplement.uses else Ui.clock(left))
		add_card(supplement.icon, supplement.display_name, small_print, _scoop_button(supplement))
	var hint := Ui.panel(Palette.CREAM, 18, 12)
	hint.add_child(_wrapped("Every gym level gives you more scoops, and you can buy one for %d gems when you run out. You can use them all at once. Timers stop while a menu is open or the game is closed." % GameState.balance.scoop_gems, 13, Palette.INK))
	list.add_child(hint)


func _scoop_button(supplement: SupplementData) -> Button:
	if GameState.scoops_of(supplement) == 0:
		var buy := Ui.button(str(GameState.balance.scoop_gems), Palette.GREEN, 17)
		buy.icon = preload("res://assets/icons/gem.png")
		buy.expand_icon = true
		buy.disabled = not GameState.can_buy_scoop(supplement)
		buy.pressed.connect(func() -> void: GameState.buy_scoop(supplement))
		return buy
	var words := "Take a\nscoop"
	if not GameState.can_take(supplement):
		words = "Working" if supplement.uses else "Timer full"
	var button := Ui.button(words, Palette.HOT_PINK, 14)
	button.disabled = not GameState.can_take(supplement)
	button.pressed.connect(func() -> void: GameState.take_scoop(supplement))
	return button
