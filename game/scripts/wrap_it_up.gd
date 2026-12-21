class_name WrapItUp
extends MiniMoment
## "Wrap It Up!": you are the director. A focus ring grows and shrinks on Bianca's
## phone. Tap when it lines up with the green ring to get the perfect take.

const SMALLEST_RING := 35.0
const BIGGEST_RING := 135.0


func _init() -> void:
	title = "WRAP IT UP!"
	hint = "Tap when the ring lines up with the green one"
	goal_text = "Get 3 good shots"
	hit_texts = ["Nice shot!", "Gorgeous!", "PERFECT TAKE!"]
	miss_text = "Blurry!"
	lost_text = "One more take..."


func build_picture(parent: Control) -> void:
	put_person(parent, "bianca", MIDDLE + Vector2(0, 105), 1.7, CharacterRig.Pose.FLEX)


# The focus ring gets thicker as well as changing colour when it lines up.
func draw_meter(canvas: Node2D) -> void:
	canvas.draw_arc(MIDDLE, _ring_size(meter.zone_center), 0, TAU, 72, Color(Palette.GREEN, 0.55), meter.zone_size * (BIGGEST_RING - SMALLEST_RING), true)
	var good := meter.is_in_zone()
	canvas.draw_arc(MIDDLE, _ring_size(meter.marker), 0, TAU, 72, Palette.INK, 13.0 if good else 8.0, true)
	canvas.draw_arc(MIDDLE, _ring_size(meter.marker), 0, TAU, 72, Palette.YELLOW if good else Color.WHITE, 7.0 if good else 3.5, true)


func _ring_size(value: float) -> float:
	return lerpf(SMALLEST_RING, BIGGEST_RING, value)
