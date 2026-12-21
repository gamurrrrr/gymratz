class_name TimingMeter
extends RefCounted
## The heart of every minigame: a marker slides back and forth, and you tap while
## it's inside the green zone. Each minigame draws it differently.

var marker := 0.0  # slides between 0 and 1
var zone_center := 0.5
var zone_size := 0.2
var speed := 0.8  # full slides per second
var _direction := 1.0


func advance(delta: float) -> void:
	marker += _direction * speed * delta
	if marker >= 1.0 or marker <= 0.0:
		marker = clampf(marker, 0.0, 1.0)
		_direction = -_direction


func is_in_zone() -> bool:
	return absf(marker - zone_center) <= zone_size / 2.0


## Puts the green zone somewhere new, away from the marker so it's never a free hit.
func move_zone() -> void:
	zone_center = randf_range(0.15, 0.4) if marker > 0.5 else randf_range(0.6, 0.85)
