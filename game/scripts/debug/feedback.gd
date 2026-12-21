class_name FeedbackBox
extends CanvasLayer
## TEST BUILDS ONLY. The ladybug button, the "what's wrong?" box and the cheats.
## Open it with the button, the F1 key, or by touching with three fingers.

signal opened

const TAGS := ["Bug", "Looks wrong", "Too hard", "Too easy", "Idea"]
const MESSAGES := {
	ReportSender.Result.SAVED: "Saved! Now tell Claude:\n\"check the feedback inbox\"",
	ReportSender.Result.GITHUB_OPENED: "GitHub opened in a new tab.\n\nClick in the big text box there, press Ctrl+V to paste the screenshot, then press the green Create button.",
	ReportSender.Result.GITHUB_NO_PICTURE: "GitHub opened in a new tab.\n\nThe screenshot was downloaded instead. Drag it into the big text box there, then press the green Create button.",
	ReportSender.Result.POPUP_BLOCKED: "Your browser blocked the new tab.\n\nAllow pop-ups for this page and press Send again, or press Copy report and paste it to Claude.",
	ReportSender.Result.FAILED: "That didn't send. Your note is still here.\n\nPress Copy report and paste it to Claude instead.",
}

var _log := LogRecorder.new()
var _sender := ReportSender.new()
var _bug := BugButton.new()
var _window := Control.new()
var _form := VBoxContainer.new()
var _done := VBoxContainer.new()
var _picture := PinPicture.new()
var _note := TextEdit.new()
var _send := Button.new()
var _message := Label.new()
var _tag_buttons := ButtonGroup.new()
var _details := {}
var _was_paused := false  # a menu may already have paused the game


func _ready() -> void:
	layer = 100
	process_mode = PROCESS_MODE_ALWAYS  # keeps working while the game is paused
	OS.add_logger(_log)
	add_child(_sender)
	_build_window()
	_bug.position = Vector2(get_viewport().get_visible_rect().size.x, 690)
	_bug.tapped.connect(open)
	add_child(_bug)
	_bug.keep_on_screen()
	get_viewport().size_changed.connect(_bug.keep_on_screen)


func _exit_tree() -> void:
	OS.remove_logger(_log)


func _input(event: InputEvent) -> void:
	var f1: bool = event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F1
	var three_fingers: bool = event is InputEventScreenTouch and event.pressed and event.index == 2
	if (f1 or three_fingers) and not _window.visible:
		get_viewport().set_input_as_handled()
		open()


func open() -> void:
	if not _bug.visible:
		return
	_was_paused = get_tree().paused
	get_tree().paused = true
	opened.emit()
	_details = _collect_details()
	# Hide the ladybug and wait for a fresh frame, so it isn't in the screenshot.
	_bug.hide()
	await RenderingServer.frame_post_draw
	var screenshot := get_viewport().get_texture().get_image()
	if screenshot == null or screenshot.is_empty():  # only happens without a real screen
		screenshot = Image.create_empty(450, 800, false, Image.FORMAT_RGB8)
	_picture.show_screenshot(_crop_to_game(screenshot))
	_form.show()
	_done.hide()
	_window.show()
	_note.grab_focus()


# On a wide computer screen, cut away the empty space beside the game.
func _crop_to_game(screenshot: Image) -> Image:
	var view_width := get_viewport().get_visible_rect().size.x
	var width := int(screenshot.get_width() * minf(1.0, 450.0 / view_width))
	return screenshot.get_region(Rect2i((screenshot.get_width() - width) / 2, 0, width, screenshot.get_height()))


func close() -> void:
	_window.hide()
	_bug.show()
	get_tree().paused = _was_paused


func build_report() -> String:
	var lines: Array[String] = ["**%s**" % _selected_tag(), "", _note.text.strip_edges(), "", "## Details", ""]
	for key: String in _details:
		lines.append("- %s: %s" % [key, _details[key]])
	lines.append("- Red pin on screenshot: %s" % ("yes" if _picture.has_pin() else "no"))
	lines.append_array(["", "## Last log lines", "", "```"])
	lines.append_array(_log.recent())
	lines.append("```")
	return "\n".join(lines)


func _on_send() -> void:
	if _note.text.strip_edges().is_empty():
		_note.placeholder_text = "Please type a few words first :)"
		return
	_send.disabled = true
	_send.text = "Sending..."
	var title := "%s: %s" % [_selected_tag(), _note.text.strip_edges().get_slice("\n", 0).left(60)]
	var result := await _sender.send(title, build_report(), _picture.image_with_pin())
	_send.disabled = false
	_send.text = "Send"
	_message.text = MESSAGES[result]
	_form.hide()
	_done.show()


func _finish() -> void:
	_note.clear()
	close()


func _selected_tag() -> String:
	return _tag_buttons.get_pressed_button().text


func _collect_details() -> Dictionary:
	var screen := get_viewport().get_visible_rect().size
	var open_menus := get_tree().get_nodes_in_group(GameMenu.GROUP).filter(func(menu: Control) -> bool: return menu.visible)
	var details := {
		"Screen": open_menus.back().get_script().get_global_name() if open_menus else "Gym floor",
		"Time": Time.get_datetime_string_from_system(true, true) + " UTC",
		"Game version": _version(),
		"Device": "%s, window %s, game view %d x %d" % [OS.get_name(), DisplayServer.window_get_size(), screen.x, screen.y],
		"Frames per second": Engine.get_frames_per_second(),
		"Gym level / XP": "%d / %d" % [GameState.gym_level, GameState.gym_xp],
		"Happiness": "%d%%" % roundi(GameState.happiness),
		"Upgrades": GameState.owned,
		"Boosts (seconds left)": GameState.boosts,
		"Coins / gems": "%d / %d" % [GameState.coins, GameState.gems],
	}
	for node in get_tree().get_nodes_in_group("debug_info"):
		details.merge(node.debug_info())
	return details


# The build robot writes build_info.json, so reports name the exact version.
func _version() -> String:
	var version: String = ProjectSettings.get_setting("application/config/version")
	if FileAccess.file_exists("res://build_info.json"):
		var info: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://build_info.json"))
		version += " (%s)" % info.commit
	return version


# ---------- Cheats: jump ahead while testing ----------

func _cheats() -> Dictionary:
	return {
		"+1,000 coins": func() -> void: GameState.add_coins(1000),
		"+10 gems": func() -> void: GameState.add_gems(10),
		"Next gym level": func() -> void: GameState.add_xp(GameState.xp_needed() - GameState.gym_xp),
		"+3 scoops": func() -> void:
			for supplement in GameState.supplements:
				GameState.scoops[supplement.id] = GameState.scoops_of(supplement) + 3
			GameState.changed.emit(),
		"Drop dumbbell": func() -> void: get_tree().call_group("debug_info", "spawn_dumbbell"),
		"Bianca hogs": func() -> void: get_tree().call_group("debug_info", "make_bianca_hog"),
		"Speed x5 on/off": func() -> void: Engine.time_scale = 1.0 if Engine.time_scale > 1.0 else 5.0,
		"Start over": func() -> void:
			Engine.time_scale = 1.0
			SaveGame.erase()
			get_tree().reload_current_scene(),
	}


# ---------- Building the window ----------

func _build_window() -> void:
	_window.set_anchors_preset(Control.PRESET_FULL_RECT)
	_window.hide()
	add_child(_window)
	var dim := ColorRect.new()
	dim.color = Color(Palette.INK, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_window.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_window.add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size.x = 420
	panel.add_theme_stylebox_override("panel", JuicyBox.make(Palette.CREAM, 22, 6, 18, false))
	center.add_child(panel)
	panel.add_child(_form)
	panel.add_child(_done)
	_build_form()
	_build_done()


func _build_form() -> void:
	_form.add_theme_constant_override("separation", 8)
	_form.add_child(_text("What should we fix?", 24))
	_form.add_child(_text("Tap the picture to point at the exact spot.", 14))
	_picture.custom_minimum_size.y = 270
	_form.add_child(_picture)

	var tags := _row()
	for tag: String in TAGS:
		var button := _button(tag, Palette.LILAC, 13)
		button.toggle_mode = true
		button.button_group = _tag_buttons
		button.button_pressed = tag == TAGS[0]
		button.add_theme_stylebox_override("pressed", JuicyBox.make(Palette.HOT_PINK, 14, 1, 8))
		tags.add_child(button)
	_form.add_child(tags)

	_note.placeholder_text = "Type what's wrong, or your idea..."
	_note.custom_minimum_size.y = 90
	_note.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_note.add_theme_color_override("font_color", Palette.INK)
	_note.add_theme_color_override("font_placeholder_color", Color(Palette.INK, 0.5))
	_note.add_theme_color_override("caret_color", Palette.INK)
	_note.add_theme_stylebox_override("normal", JuicyBox.make(Color.WHITE, 12, 0, 10, false))
	_note.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	_form.add_child(_note)

	var actions := _row()
	var cancel := _button("Cancel", Color("A3ABBF"), 18)
	cancel.pressed.connect(close)
	_setup_button(_send, "Send", Palette.GREEN, 18)
	_send.pressed.connect(_on_send)
	for button: Button in [cancel, _send]:
		button.custom_minimum_size.x = 150
		actions.add_child(button)
	_form.add_child(actions)

	_form.add_child(_text("Testing cheats", 14))
	var cheats := _row()
	var actions_by_name := _cheats()
	for cheat: String in actions_by_name:
		var button := _button(cheat, Palette.SKY, 12)
		button.pressed.connect(func() -> void:
			close()
			actions_by_name[cheat].call())
		cheats.add_child(button)
	_form.add_child(cheats)


func _build_done() -> void:
	_done.add_theme_constant_override("separation", 16)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.custom_minimum_size.x = 380
	_message.add_theme_color_override("font_color", Palette.INK)
	_message.add_theme_font_size_override("font_size", 18)
	_done.add_child(_message)
	var actions := _row()
	var copy := _button("Copy report", Palette.LILAC, 16)
	copy.pressed.connect(func() -> void: DisplayServer.clipboard_set(build_report()))
	var back := _button("Back", Color("A3ABBF"), 16)
	back.pressed.connect(func() -> void:
		_done.hide()
		_form.show())
	var finish := _button("Keep playing", Palette.GREEN, 16)
	finish.pressed.connect(_finish)
	for button: Button in [copy, back, finish]:
		actions.add_child(button)
	_done.add_child(actions)


func _row() -> HFlowContainer:
	var row := HFlowContainer.new()
	row.alignment = FlowContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("h_separation", 6)
	row.add_theme_constant_override("v_separation", 6)
	return row


func _text(words: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = words
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_color", Palette.INK)
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _button(words: String, color: Color, font_size: int) -> Button:
	var button := Button.new()
	_setup_button(button, words, color, font_size)
	return button


func _setup_button(button: Button, words: String, color: Color, font_size: int) -> void:
	button.text = words
	button.add_theme_font_size_override("font_size", font_size)
	JuicyBox.style_button(button, color)
