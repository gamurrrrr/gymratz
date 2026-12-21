class_name Hud
extends Control
## The bar at the top of the screen: gym name, coins, gems and your current task.

var _coins := Label.new()
var _gems := Label.new()
var _task_count := Label.new()
var _task_bar := ProgressBar.new()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_icon("portrait", Vector2(8, 8), 60)
	_label(Label.new(), Vector2(72, 10), "The Rat Shack", 16, true)
	_label(Label.new(), Vector2(72, 32), "Lv %d %s" % [GameState.gym_level, GameState.gym_level_name()], 12, true)

	_pill(Rect2(222, 12, 118, 38), Palette.PILL)
	_icon("coin", Vector2(218, 10), 38)
	_label(_coins, Vector2(260, 17), "0", 18)
	_pill(Rect2(352, 12, 88, 38), Palette.PILL)
	_icon("gem", Vector2(350, 12), 36)
	_label(_gems, Vector2(390, 17), "0", 18)

	_pill(Rect2(222, 60, 218, 42), Color.WHITE)
	_icon("dumbbell", Vector2(228, 66), 42)
	_label(Label.new(), Vector2(276, 62), "Return %d dumbbells" % GameState.balance.task_dumbbells, 13, false, Palette.INK)
	_label(_task_count, Vector2(405, 78), "", 13, false, Palette.INK)
	_task_bar.position = Vector2(276, 82)
	_task_bar.show_percentage = false
	_task_bar.max_value = GameState.balance.task_dumbbells
	_task_bar.add_theme_stylebox_override("background", _bar_style(Color("E6DDF5")))
	_task_bar.add_theme_stylebox_override("fill", _bar_style(Palette.YELLOW))
	_task_bar.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_task_bar)
	_task_bar.size = Vector2(122, 12)

	GameState.changed.connect(_refresh)
	GameState.task_completed.connect(func(reward: int) -> void:
		PopText.show_at(self, Vector2(225, 300), "Task done! +$%d" % reward, Palette.YELLOW, 30))
	_refresh()


func _refresh() -> void:
	_coins.text = str(GameState.coins)
	_gems.text = str(GameState.gems)
	_task_count.text = "%d/%d" % [GameState.task_progress, GameState.balance.task_dumbbells]
	_task_bar.value = GameState.task_progress


func _pill(rect: Rect2, color: Color) -> void:
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel", JuicyBox.make(color, 17))
	panel.position = rect.position
	panel.size = rect.size
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(panel)


func _icon(icon_name: String, at: Vector2, width: float) -> void:
	var icon := TextureRect.new()
	icon.texture = load("res://assets/icons/%s.png" % icon_name)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.position = at
	icon.size = Vector2(width, width * icon.texture.get_height() / icon.texture.get_width())
	icon.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(icon)


func _label(label: Label, at: Vector2, words: String, font_size: int, outlined := false, color := Color.WHITE) -> void:
	label.text = words
	label.position = at
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if outlined:
		label.add_theme_color_override("font_outline_color", Palette.INK)
		label.add_theme_constant_override("outline_size", 7)
	add_child(label)


func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Palette.INK
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	return style
