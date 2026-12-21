class_name SettingsMenu
extends GameMenu
## Music and sound volume, vibration, and kilos or pounds.

func _init() -> void:
	super("SETTINGS")


func build_list() -> void:
	_add_slider("Music", "Music")
	_add_slider("Sound effects", "Sounds")
	var button := Ui.button("On" if Sound.vibration else "Off", Palette.GREEN if Sound.vibration else Palette.GREY, 18)
	button.pressed.connect(func() -> void:
		Sound.vibration = not Sound.vibration
		Sound.save_settings()
		Sound.vibrate(80)
		_refresh())
	add_card(preload("res://assets/icons/arm.png"), "Vibration", "A little buzz for big moments, on phones that can.", button)
	var unit := Ui.button("lbs" if Sound.use_pounds else "kg", Palette.SKY, 18)
	unit.pressed.connect(func() -> void:
		Sound.use_pounds = not Sound.use_pounds
		Sound.save_settings()
		_refresh())
	add_card(preload("res://assets/icons/barbell.png"), "Weights", "Show kilos or pounds.", unit)


func _add_slider(title: String, bus: String) -> void:
	var card := Ui.panel(Color.WHITE, 18, 14)
	var words := Ui.column(8)
	var name_and_number := Ui.label("", 17)
	var show_number := func() -> void: name_and_number.text = "%s: %d%%" % [title, roundi(Sound.volumes[bus] * 100)]
	show_number.call()
	words.add_child(name_and_number)
	var slider := HSlider.new()
	slider.focus_mode = FOCUS_NONE
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = Sound.volumes[bus]
	slider.custom_minimum_size.y = 40
	var line := StyleBoxFlat.new()
	line.bg_color = Palette.SOFT
	line.border_color = Palette.INK
	line.set_border_width_all(2)
	line.set_corner_radius_all(8)
	line.content_margin_top = 8
	line.content_margin_bottom = 8
	var filled := line.duplicate()
	filled.bg_color = Palette.GREEN
	slider.add_theme_stylebox_override("slider", line)
	slider.add_theme_stylebox_override("grabber_area", filled)
	slider.add_theme_stylebox_override("grabber_area_highlight", filled)
	for state: String in ["grabber", "grabber_highlight"]:
		slider.add_theme_icon_override(state, preload("res://assets/icons/knob.png"))
	slider.value_changed.connect(func(volume: float) -> void:
		Sound.set_volume(bus, volume)
		Sound.save_settings()
		show_number.call())
	slider.drag_ended.connect(func(_changed: bool) -> void: Sound.play("coin"))
	words.add_child(slider)
	card.add_child(words)
	list.add_child(card)
