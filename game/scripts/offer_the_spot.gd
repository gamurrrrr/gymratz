class_name OfferTheSpot
extends MiniMoment
## "Offer the Spot": someone is on Nana Dot's deadlift platform, and she is staring
## at them. Tap in the green twice to politely move them to another machine.

const BAR := Rect2(110, 500, 230, 22)


func _init() -> void:
	title = "OFFER THE SPOT"
	hint = "Tap in the green to say it politely"
	hits_needed = 2
	goal_text = "Be polite 2 times"
	hit_texts = ["Excuse me, friend...", "Of course! All yours, Nana!"]
	miss_text = "Umm... awkward."
	lost_text = "They ran away!"
	frame_color = Palette.ORANGE


func build_picture(parent: Control) -> void:
	put_person(parent, "guest3", MIDDLE + Vector2(-70, 80), 1.35, CharacterRig.Pose.DEADLIFT).hold("barbell")
	put_person(parent, "dot", MIDDLE + Vector2(75, 80), 1.45)


func draw_meter(canvas: Node2D) -> void:
	draw_bar(canvas, BAR)
