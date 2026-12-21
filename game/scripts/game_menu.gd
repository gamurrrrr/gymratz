class_name GameMenu
extends Control
## The base for full-screen menus (Upgrades and Supps). It has a back button, a
## title, your coins, and a list you can scroll. The game pauses while it's open.

const GROUP := "pausing_menus"
const HEADER := 84.0

var list := Ui.column(10)
var _coins := Ui.label("", 18, Color.WHITE)
var _scroll := ScrollContainer.new()


func _init(title: String) -> void:
	hide()
	add_to_group(GROUP)
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_preset(PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Palette.GRAPE
	background.set_anchors_preset(PRESET_FULL_RECT)
	add_child(background)

	var column := Control.new()  # keeps the menu phone-shaped on wide screens
	column.set_anchors_preset(PRESET_CENTER_TOP)
	column.anchor_bottom = 1.0
	column.offset_left = -225
	column.offset_right = 225
	column.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(column)

	var back := Ui.button("<", Palette.YELLOW, 26)
	back.position = Vector2(14, 18)
	back.size = Vector2(50, 50)
	back.pressed.connect(close)
	column.add_child(back)
	var heading := Ui.label(title, 30, Color.WHITE, true)
	heading.position = Vector2(80, 22)
	column.add_child(heading)
	var pill := Ui.panel(Palette.PILL, 17, 4)
	pill.position = Vector2(316, 22)
	pill.custom_minimum_size.x = 120
	var money := Ui.row(4)
	money.add_child(Ui.icon("coin", 30))
	money.add_child(_coins)
	pill.add_child(money)
	column.add_child(pill)

	_scroll.set_anchors_preset(PRESET_FULL_RECT)
	_scroll.offset_top = HEADER
	_scroll.offset_left = 12
	_scroll.offset_right = -6
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_scroll)
	var padding := MarginContainer.new()
	padding.size_flags_horizontal = SIZE_EXPAND_FILL
	padding.mouse_filter = MOUSE_FILTER_IGNORE
	padding.add_theme_constant_override("margin_right", 8)
	padding.add_theme_constant_override("margin_bottom", 24)
	padding.add_child(list)
	_scroll.add_child(padding)
	GameState.changed.connect(func() -> void:
		if visible:
			_refresh())


func open() -> void:
	show()
	_scroll.scroll_vertical = 0
	get_tree().paused = true
	_refresh()


func close() -> void:
	hide()
	unpause_if_done(get_tree())


## Continues the game, unless another menu is still open.
static func unpause_if_done(tree: SceneTree) -> void:
	tree.paused = tree.get_nodes_in_group(GROUP).any(func(menu: CanvasItem) -> bool: return menu.visible)


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


func _refresh() -> void:
	_coins.text = Ui.number(GameState.coins)
	for old in list.get_children():
		list.remove_child(old)
		old.queue_free()
	build_list()


## Each menu fills "list" with its own rows here.
func build_list() -> void:
	pass


## A white card with a picture, a name, some small print and room for a button
## (or something else on the right).
func add_card(image: Texture2D, title: String, small_print: String, button: Control) -> Control:
	var card := Ui.panel(Color.WHITE, 18, 10)
	var row := Ui.row(10)
	row.add_child(Ui.picture(image, Vector2(64, 56)))
	var words := Ui.column(0)
	words.size_flags_horizontal = SIZE_EXPAND_FILL
	words.size_flags_vertical = SIZE_SHRINK_CENTER
	words.add_child(_wrapped(title, 17, Palette.INK))
	words.add_child(_wrapped(small_print, 12, Color(Palette.INK, 0.75)))
	row.add_child(words)
	button.custom_minimum_size = Vector2(108, 48)
	button.size_flags_vertical = SIZE_SHRINK_CENTER
	row.add_child(button)
	card.add_child(row)
	list.add_child(card)
	return card


func _wrapped(words: String, font_size: int, color: Color) -> Label:
	var text := Ui.label(words, font_size, color)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return text
