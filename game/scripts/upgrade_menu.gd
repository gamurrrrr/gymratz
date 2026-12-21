class_name UpgradeMenu
extends GameMenu
## Where you spend coins. Every upgrade gives Gym XP, which levels up the gym.

func _init() -> void:
	super("UPGRADES")


func build_list() -> void:
	_add_level_card()
	# What you can buy now comes first, then what needs a higher gym level, then finished things.
	var upgrades := GameState.all_upgrades()
	upgrades.sort_custom(func(a: UpgradeData, b: UpgradeData) -> bool: return _order(a) < _order(b))
	for item in upgrades:
		add_card(item.picture(GameState.level_of(item)), item.name_at(GameState.level_of(item)), _small_print(item), _buy_button(item))


func _order(item: UpgradeData) -> int:
	if GameState.is_maxed(item):
		return 1 << 40
	var levels_away := maxi(0, GameState.level_needed_for(item) - GameState.gym_level)
	return (levels_away << 32) + GameState.cost_of(item)


func _small_print(item: UpgradeData) -> String:
	var level := GameState.level_of(item)
	return "%s\n%s" % ["Level %d" % level if level > 0 else "Not bought yet", "Fully upgraded!" if GameState.is_maxed(item) else item.next_perk(level)]


func _buy_button(item: UpgradeData) -> Button:
	if GameState.is_maxed(item):
		return _grey_button("MAX")
	if GameState.gym_level < GameState.level_needed_for(item):
		return _grey_button("Gym Lv %d" % GameState.level_needed_for(item))
	var button := Ui.button(Ui.number(GameState.cost_of(item)), Palette.GREEN, 17)
	button.icon = preload("res://assets/icons/coin.png")
	button.expand_icon = true
	button.disabled = not GameState.can_buy(item)
	button.pressed.connect(func() -> void: GameState.buy(item))
	return button


func _grey_button(words: String) -> Button:
	var button := Ui.button(words, Palette.GREY, 14)
	button.disabled = true
	return button


func _add_level_card() -> void:
	var card := Ui.panel(Palette.YELLOW, 20, 14)
	var words := Ui.column(6)
	words.add_child(Ui.label("Level %d: %s" % [GameState.gym_level, GameState.gym_level_name()], 20))
	var bar := Ui.bar(Palette.GREEN, 20)
	words.add_child(bar)
	if GameState.is_top_level():
		bar.value = bar.max_value
		words.add_child(_wrapped("Top level! Your gym is the best in town.", 13, Palette.INK))
	else:
		bar.max_value = GameState.xp_needed()
		bar.value = GameState.gym_xp
		var next := GameState.gym_level + 1
		words.add_child(Ui.label("%d/%d Gym XP. Buy upgrades to fill the bar." % [GameState.gym_xp, GameState.xp_needed()], 13))
		words.add_child(_wrapped("Level %d brings: %s" % [next, ", ".join(GameState.unlocks_at(next))], 13, Palette.INK))
	card.add_child(words)
	list.add_child(card)
