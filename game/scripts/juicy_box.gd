class_name JuicyBox
extends StyleBox
## The chunky rounded "candy" look from Style A: plum outline, darker lip
## underneath, and a white shine on top. Used for every button and panel.

var fill := Color.WHITE
var radius := 16
var lip := 4.0
var shine := true


static func make(color: Color, corner := 16, lip_size := 4.0, margin := 10.0, has_shine := true) -> JuicyBox:
	var box := JuicyBox.new()
	box.fill = color
	box.radius = corner
	box.lip = lip_size
	box.shine = has_shine
	box.set_content_margin_all(margin)
	box.content_margin_bottom = margin + lip_size
	return box


func _draw(canvas_item: RID, rect: Rect2) -> void:
	var top := Rect2(rect.position, rect.size - Vector2(0, lip))
	_flat(fill.darkened(0.35)).draw(canvas_item, Rect2(top.position + Vector2(0, lip), top.size))
	_flat(fill).draw(canvas_item, top)
	if shine and top.size.x > 24:
		var glint := StyleBoxFlat.new()
		glint.bg_color = Color(1, 1, 1, 0.35)
		glint.set_corner_radius_all(3)
		glint.draw(canvas_item, Rect2(top.position + Vector2(9, 5), Vector2(top.size.x - 18, minf(5, top.size.y / 5))))


func _flat(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Palette.INK
	style.set_border_width_all(3)
	style.set_corner_radius_all(radius)
	return style


## Gives a normal button the candy look, with a "squish" when pressed.
static func style_button(button: Button, color: Color, corner := 14, margin := 8.0) -> void:
	button.add_theme_stylebox_override("normal", make(color, corner, 4, margin))
	button.add_theme_stylebox_override("hover", make(color.lightened(0.12), corner, 4, margin))
	button.add_theme_stylebox_override("pressed", make(color.darkened(0.12), corner, 1, margin))
	button.add_theme_stylebox_override("disabled", make(color.lerp(Color.GRAY, 0.6), corner, 4, margin))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_disabled_color"]:
		button.add_theme_color_override(state, Color.WHITE)
	button.add_theme_color_override("font_outline_color", Palette.INK)
	button.add_theme_constant_override("outline_size", 6)
