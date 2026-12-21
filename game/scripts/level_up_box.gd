class_name LevelUpBox
extends Control
## The party when your gym levels up: confetti, presents, and what's new.
## It also shows other good news, like what you earned while you were away.

var _waiting: Array[Dictionary] = []  # more than one can come at once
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
	GameState.leveled_up.connect(_announce_level)


func announce(title: String, news: String) -> void:
	_waiting.append({"title": title, "news": news})
	if not visible:
		_show_next()


func _announce_level(level: int) -> void:
	var lines := PackedStringArray()
	for news in GameState.unlocks_at(level):
		lines.append(news)
	lines.append("+%d gems" % GameState.levels.gem_reward[level - 1])
	var free_scoops := GameState.levels.scoop_reward[level - 1]
	if free_scoops:
		lines.append("+%d %s of each supplement" % [free_scoops, "scoop" if free_scoops == 1 else "scoops"])
	if GameState.is_top_level():
		announce("GRAND RE-OPENING!\n%s" % GameState.gym_level_name(),
			"You did it! The best gym in town.\nAll the regulars are coming to celebrate,\nand Squeak has turned gold.\n%s\nA second gym is coming in an update!" % "\n".join(lines))
		return
	announce("GYM LEVEL %d!\n%s" % [level, GameState.levels.names[level - 1]], "\n".join(lines))


func _show_next() -> void:
	_title.text = _waiting[0].title
	_news.text = _waiting[0].news
	show()
	get_tree().paused = true
	Poof.confetti(self, get_viewport_rect().size * Vector2(0.5, 0.4))


func _next() -> void:
	_waiting.pop_front()
	if _waiting:
		_show_next()
		return
	hide()
	GameMenu.unpause_if_done(get_tree())
