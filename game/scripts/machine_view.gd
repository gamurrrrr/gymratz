class_name MachineView
extends Node2D
## The pictures of one machine. They were photographed from a 3D model (see tools/art).
## "flat" is the part everyone stands on or in front of: shadows, mats, mirrors.
## Tall parts are cut into thin strips. Each strip is sorted by where it touches
## the floor, so people can walk in front of, behind and around the machine.

const STRIP := 16.0  # how wide each strip is on screen
const SEE_THROUGH := 0.45
const BODY := Vector2(0, -30)  # the middle of a person, above their feet

var flat := Sprite2D.new()
var _strips: Array[Sprite2D] = []


func _init() -> void:
	y_sort_enabled = true
	flat.centered = false
	flat.scale = Vector2.ONE * CharacterRig.ART_SCALE


func show_pictures(pictures: Dictionary) -> void:
	for strip in _strips:
		strip.queue_free()
	_strips.clear()
	flat.visible = pictures.flat != null
	if pictures.flat:
		flat.texture = GymView.picture(pictures.flat.picture)
		flat.position = Vector2(pictures.flat.corner[0], pictures.flat.corner[1])
	for part: Dictionary in pictures.tall:
		_add_strips(part)


## Turns see-through while you're hidden behind it, so you never lose yourself.
func fade_if_hiding(feet: Vector2, delta: float) -> void:
	var hiding := _strips.any(func(strip: Sprite2D) -> bool:
		return feet.y < strip.position.y and strip.get_rect().has_point(strip.to_local(feet + BODY)))
	modulate.a = move_toward(modulate.a, SEE_THROUGH if hiding else 1.0, delta * 3.0)


func _add_strips(part: Dictionary) -> void:
	var texture := GymView.picture(part.picture)
	var corner := Vector2(part.corner[0], part.corner[1])
	var base := Rect2(part.footprint[0], part.footprint[1], 0, 0).expand(Vector2(part.footprint[2], part.footprint[3]))
	var size := texture.get_size() * CharacterRig.ART_SCALE
	for i in ceili(size.x / STRIP):
		var left := i * STRIP
		var width := minf(STRIP, size.x - left)
		var strip := Sprite2D.new()
		strip.texture = texture
		strip.centered = false
		strip.scale = Vector2.ONE * CharacterRig.ART_SCALE
		strip.region_enabled = true
		strip.region_rect = Rect2(left, 0, width, size.y)
		strip.region_rect = Rect2(strip.region_rect.position / CharacterRig.ART_SCALE, strip.region_rect.size / CharacterRig.ART_SCALE)
		strip.position = Vector2(corner.x + left, _floor_line(base, corner.x + left + width / 2))
		strip.offset.y = (corner.y - strip.position.y) / CharacterRig.ART_SCALE
		add_child(strip)
		_strips.append(strip)


# How far down the screen the middle of the base is, straight below this strip.
func _floor_line(base: Rect2, screen_x: float) -> float:
	# On screen, "straight down" means x - y stays the same on the floor plan.
	var difference := clampf(screen_x / Iso.PLAN.x.x, base.position.x - base.end.y, base.end.x - base.position.y)
	var back := maxf(base.position.x, base.position.y + difference)
	var front := minf(base.end.x, base.end.y + difference)
	var middle := (back + front) / 2
	return Iso.to_screen(Vector2(middle, middle - difference)).y
