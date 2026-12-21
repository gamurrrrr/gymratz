class_name LevelUpBox
extends Control
## The party when your gym levels up: confetti, presents, and what's new.

var _levels: Array[int] = []  # more than one level can come at once
var _title := Ui.label("", 26, Color.WHITE, true)
var _news := Ui.label("", 16)
var _button := Ui.button("Let's go!", Palette.GREEN, 20)


func _init() -> void:
	hide()
	add_to_group(GameMenu.GROUP)
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_preset(PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(Palette.INK, 0.6)
	dim.set_anchors_preset(PRESET_FULL_RECT)
	add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size.x = 380
	card.add_theme_stylebox_override("panel", JuicyBox.make(Palette.YELLOW, 24, 6, 20))
	center.add_child(card)
	var words := Ui.column(14)
	card.add_child(words)
	for text: Label in [_title, _news]:
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		words.add_child(text)
	_button.pressed.connect(_next)
	words.add_child(_button)
	GameState.leveled_up.connect(func(level: int) -> void:
		_levels.append(level)
		if not visible:
			_show_level())


func _show_level() -> void:
	var level: int = _levels[0]
	_title.text = "GYM LEVEL %d!\n%s" % [level, GameState.levels.names[level - 1]]
	var lines := PackedStringArray()
	for news in GameState.unlocks_at(level):
		lines.append(news)
	lines.append("+%d gems" % GameState.levels.gem_reward[level - 1])
	var free_scoops := GameState.levels.scoop_reward[level - 1]
	if free_scoops:
		lines.append("+%d %s of each supplement" % [free_scoops, "scoop" if free_scoops == 1 else "scoops"])
	_news.text = "\n".join(lines)
	show()
	get_tree().paused = true
	Poof.confetti(self, Vector2(size.x / 2, size.y * 0.4))


func _next() -> void:
	_levels.pop_front()
	if _levels:
		_show_level()
		return
	hide()
	GameMenu.unpause_if_done(get_tree())
