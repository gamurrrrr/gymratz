class_name PopText
extends Label
## Little words that pop up and float away, like "+$10".
## "stay" keeps them up for longer, in seconds.

static func show_at(parent: Node, where: Vector2, message: String, color: Color, size := 16, stay := 0.0) -> void:
	var label := PopText.new()
	label.text = message
	label.z_index = 50
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Palette.INK)
	label.add_theme_constant_override("outline_size", 8)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	label.reset_size()
	label.pivot_offset = label.size / 2
	label.position = where - label.size / 2
	label.scale = Vector2.ZERO
	var pop := label.create_tween()
	pop.tween_property(label, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop.tween_interval(stay)
	pop.tween_property(label, "position:y", label.position.y - 28, 0.6)
	pop.parallel().tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.2)
	pop.tween_callback(label.queue_free)
