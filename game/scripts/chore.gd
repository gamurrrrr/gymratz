class_name Chore
extends Node2D
## A little job in the gym: mop this, fix that, help someone out. Stand next to it
## and the ring fills up. Walk away and it slowly empties again.

signal finished  # you did it
signal gone  # it's not there any more, whether you did it or not

var data: ChoreData
var view := Standee.new()
var following: Node2D  # the member it belongs to, if it moves around
var seconds_left := INF  # some jobs sort themselves out in the end

var _progress := 0.0
var _bubble := Node2D.new()


static func create(what: ChoreData, where: Vector2) -> Chore:
	var chore := Chore.new()
	chore.data = what
	chore.position = where
	return chore


func _ready() -> void:
	if data.floor_picture:
		var mess := Sprite2D.new()
		mess.texture = data.floor_picture
		mess.scale = Vector2.ONE * CharacterRig.ART_SCALE
		view.add_child(mess)
	_bubble.position = Vector2(0, -118 if data.icon else -34)
	_bubble.z_index = 22
	_bubble.draw.connect(_draw_bubble)
	view.add_child(_bubble)


## Called all the time by the gym, which knows whether you are close enough.
func work(delta: float, player_is_near: bool) -> void:
	if is_instance_valid(following):
		position = following.position
	seconds_left -= delta
	if seconds_left <= 0.0:
		remove()
		return
	_progress = clampf(_progress + (delta if player_is_near else -delta * 0.5) / data.seconds, 0.0, 1.0)
	_bubble.queue_redraw()
	if _progress >= 1.0:
		remove()
		finished.emit()


func remove() -> void:
	if not is_queued_for_deletion():
		queue_free()
		gone.emit()


func _draw_bubble() -> void:
	if data.icon:
		_bubble.draw_colored_polygon([Vector2(-7, 13), Vector2(7, 13), Vector2(0, 25)], Palette.INK)
		_bubble.draw_circle(Vector2.ZERO, 19.0, Palette.INK, true, -1.0, true)
		_bubble.draw_circle(Vector2.ZERO, 16.5, Color.WHITE, true, -1.0, true)
		var size := data.icon.get_size() * CharacterRig.ART_SCALE * 0.68
		_bubble.draw_texture_rect(data.icon, Rect2(-size / 2, size), false)
	if _progress > 0.0:
		_bubble.draw_arc(Vector2.ZERO, 18.0, 0, TAU, 40, Palette.INK, 9.0, true)
		_bubble.draw_arc(Vector2.ZERO, 18.0, -PI / 2, -PI / 2 + TAU * _progress, 40, Palette.GREEN, 5.0, true)
