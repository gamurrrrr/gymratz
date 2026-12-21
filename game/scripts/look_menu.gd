class_name LookMenu
extends GameMenu
## Your Look: pick a skin tone, a hairstyle, an outfit and a body build. Some cost coins or gems,
## and some are presents from regulars who are your best gym buddies.

const TITLES := ["Skin tone", "Hair", "Outfits", "Body build"]
const TILE := Vector2(96, 128)


func _init() -> void:
	super("YOUR LOOK")


func build_list() -> void:
	var stage := Ui.panel(Palette.YELLOW, 20, 10)
	stage.custom_minimum_size.y = 190
	var spot := Control.new()
	spot.mouse_filter = MOUSE_FILTER_IGNORE
	var you := CharacterRig.new()
	you.dress(GameState.look, 1.45)
	you.position = Vector2(200, 164)
	spot.add_child(you)
	stage.add_child(spot)
	list.add_child(stage)
	for kind in TITLES.size():
		list.add_child(Ui.label(TITLES[kind], 20, Color.WHITE, true))
		var grid := GridContainer.new()
		grid.columns = 4
		grid.mouse_filter = MOUSE_FILTER_IGNORE
		grid.add_theme_constant_override("h_separation", 8)
		grid.add_theme_constant_override("v_separation", 10)
		for item in GameState.looks:
			if item.kind == kind:
				grid.add_child(_tile(item))
		list.add_child(grid)


func _tile(item: LookData) -> Button:
	var has := GameState.has_look(item)
	var wearing := GameState.look[item.kind] == item.id
	var button := Ui.button("", Palette.GREEN if wearing else (Color.WHITE if has or GameState.can_buy_look(item) else Palette.GREY))
	button.custom_minimum_size = TILE
	button.pressed.connect(func() -> void:
		if has:
			GameState.wear(item)
		elif GameState.can_buy_look(item):
			Sound.play("buy")
			GameState.buy_look(item))
	# A little you, wearing it.
	var look := GameState.look.duplicate()
	look[item.kind] = item.id
	var you := CharacterRig.new()
	you.dress(look, 0.68)
	you.position = Vector2(TILE.x / 2, 82)
	button.add_child(you)
	var words := Ui.label(_words(item, has, wearing), 11, Palette.INK)
	words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # before the size, or long words push it wider
	words.position = Vector2(2, 88)
	words.size = Vector2(TILE.x - 4, 34)
	button.add_child(words)
	return button


func _words(item: LookData, has: bool, wearing: bool) -> String:
	if wearing:
		return "Wearing"
	if has:
		return item.display_name
	if item.friend:
		var person: MemberData = GameState.regulars.filter(func(p: MemberData) -> bool: return p.id == item.friend)[0]
		return "4 hearts with %s" % person.display_name
	if item.strength_level:
		return "Strength level %d" % item.strength_level
	return "%s\n$%s" % [item.display_name, Ui.number(item.coins)] if item.coins else "%s\n%d gems" % [item.display_name, item.gems]
