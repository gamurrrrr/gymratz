class_name PinPicture
extends TextureRect
## Shows the screenshot. Tap it to drop a red pin on the spot you mean.

const PIN_RADIUS := 9.0

var _pin := Vector2(-1, -1)  # from 0 to 1 across the picture; -1 means "no pin yet"


func _init() -> void:
	expand_mode = EXPAND_IGNORE_SIZE
	stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	mouse_filter = MOUSE_FILTER_STOP


func show_screenshot(image: Image) -> void:
	texture = ImageTexture.create_from_image(image)
	_pin = Vector2(-1, -1)
	queue_redraw()


func has_pin() -> bool:
	return _pin.x >= 0.0


## The screenshot with the pin drawn onto it, ready to send.
func image_with_pin() -> Image:
	var image := texture.get_image()
	image.convert(Image.FORMAT_RGB8)
	if has_pin():
		var center := Vector2i(_pin * Vector2(image.get_size()))
		var radius := maxi(8, int(PIN_RADIUS * image.get_width() / _picture_area().size.x))
		_stamp_circle(image, center, radius, Color.WHITE)
		_stamp_circle(image, center, int(radius * 0.75), Palette.RED)
	return image


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var area := _picture_area()
		if area.has_point(event.position):
			_pin = (event.position - area.position) / area.size
			queue_redraw()


func _draw() -> void:
	if has_pin():
		var area := _picture_area()
		draw_circle(area.position + _pin * area.size, PIN_RADIUS, Color.WHITE)
		draw_circle(area.position + _pin * area.size, PIN_RADIUS * 0.75, Palette.RED)


# The picture keeps its shape, so there can be empty space beside it.
func _picture_area() -> Rect2:
	var picture := texture.get_size()
	var shown := picture * minf(size.x / picture.x, size.y / picture.y)
	return Rect2((size - shown) / 2.0, shown)


func _stamp_circle(image: Image, center: Vector2i, radius: int, color: Color) -> void:
	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			var spot := center + Vector2i(x, y)
			if x * x + y * y <= radius * radius and Rect2i(Vector2i.ZERO, image.get_size()).has_point(spot):
				image.set_pixelv(spot, color)
