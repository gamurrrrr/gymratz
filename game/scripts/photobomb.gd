class_name Photobomb
extends MiniMoment
## "Photobomb!": Kai won't leave the mirror. Tap at the exact moment he snaps his
## selfie, so you and Squeak jump into the picture. Three times and he gives up laughing.

const BAR := Rect2(110, 500, 230, 22)

var _you: CharacterRig
var _rat := Sprite2D.new()


func _init() -> void:
	title = "PHOTOBOMB!"
	hint = "Tap when the marker is in the green to jump in"
	goal_text = "Ruin 3 selfies"
	hit_texts = ["Hey!", "Not again!", "Haha, okay, you win!"]
	miss_text = "Too early or too late!"
	lost_text = "Got my selfie!"
	frame_color = Palette.SKY


func build_picture(parent: Control) -> void:
	_you = put_person(parent, "you", MIDDLE + Vector2(-80, 85), 1.3, CharacterRig.Pose.FLEX)
	put_person(parent, "kai", MIDDLE + Vector2(15, 85), 1.6, CharacterRig.Pose.FLEX)
	_rat.texture = preload("res://assets/icons/squeak.png")
	_rat.scale = Vector2.ONE * 0.6
	_rat.position = MIDDLE + Vector2(100, 40)
	parent.add_child(_rat)
	visibility_changed.connect(_hide_bombers)
	_hide_bombers()


func draw_meter(canvas: Node2D) -> void:
	draw_bar(canvas, BAR)


func on_hit() -> void:
	_you.show()
	_rat.visible = hits > 1  # Squeak wants to join in too
	var flash := ColorRect.new()  # the camera flash
	flash.size = SCREEN.size - Vector2(20, 20)
	flash.position = SCREEN.position + Vector2(10, 10)
	flash.mouse_filter = MOUSE_FILTER_IGNORE
	_you.get_parent().add_child(flash)
	var fade := flash.create_tween()
	fade.tween_property(flash, "modulate:a", 0.0, 0.35)
	fade.tween_callback(flash.queue_free)


func _hide_bombers() -> void:
	_you.hide()
	_rat.hide()
