class_name Ui
## Small helpers for building menus, so every screen looks the same.

static func label(words: String, font_size: int, color := Palette.INK, outlined := false) -> Label:
	var text := Label.new()
	text.text = words
	text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	text.add_theme_font_size_override("font_size", font_size)
	text.add_theme_color_override("font_color", color)
	if outlined:
		text.add_theme_color_override("font_outline_color", Palette.INK)
		text.add_theme_constant_override("outline_size", 7)
	return text


## The game counts in kilos. This shows them the way the player chose in Settings.
static func weight(kilos: int) -> String:
	return "%d lbs" % roundi(kilos * 2.20462) if Sound.use_pounds else "%d kg" % kilos


static func picture(texture: Texture2D, box: Vector2) -> TextureRect:
	var image := TextureRect.new()
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = box
	image.size = box
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return image


static func icon(icon_name: String, width: float) -> TextureRect:
	return picture(load("res://assets/icons/%s.png" % icon_name), Vector2(width, width))


static func bar(color: Color, height := 12.0) -> ProgressBar:
	var progress := ProgressBar.new()
	progress.show_percentage = false
	progress.step = 0.0
	progress.custom_minimum_size.y = height
	progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	progress.add_theme_stylebox_override("background", _bar_style(Palette.SOFT))
	progress.add_theme_stylebox_override("fill", _bar_style(color))
	return progress


static func panel(color: Color, corner := 17, margin := 10.0) -> PanelContainer:
	var box := PanelContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_stylebox_override("panel", JuicyBox.make(color, corner, 4, margin))
	return box


static func button(words: String, color: Color, font_size := 16) -> Button:
	var pressable := Button.new()
	pressable.text = words
	pressable.focus_mode = Control.FOCUS_NONE  # so the arrow keys keep walking
	pressable.mouse_filter = Control.MOUSE_FILTER_PASS  # so you can still drag a list
	pressable.add_theme_font_size_override("font_size", font_size)
	JuicyBox.style_button(pressable, color)
	pressable.pressed.connect(Sound.play.bind("tap"))
	return pressable


static func column(gap := 8) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", gap)
	return box


static func row(gap := 8) -> HBoxContainer:
	var box := HBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", gap)
	return box


## 1240 becomes "1,240", and very big numbers get shorter: "125k" or "3.4M".
static func number(amount: int) -> String:
	if amount >= 1_000_000:
		return "%.1fM" % (floorf(amount / 100_000.0) / 10.0)
	if amount >= 100_000:
		return "%dk" % (amount / 1000)
	if amount >= 1000:
		return "%d,%03d" % [amount / 1000, amount % 1000]
	return str(amount)


## Seconds as a clock, like "2:41".
static func clock(seconds: float) -> String:
	var whole := ceili(seconds)
	return "%d:%02d" % [whole / 60, whole % 60]


static func _bar_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Palette.INK
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	return style
