class_name PathFinder
extends RefCounted
## Finds a way around the equipment. The floor is a grid of small squares, and
## squares covered by something solid are blocked (Godot's A* does the maths).

const SQUARE := 10
const SHOULDER_ROOM := 8.0  # keep this far from solid things

var _grid := AStarGrid2D.new()


func _init(floor_area: Rect2) -> void:
	_grid.region = Rect2i((floor_area.position / SQUARE).floor(), (floor_area.size / SQUARE).ceil())
	_grid.cell_size = Vector2(SQUARE, SQUARE)
	_grid.offset = _grid.cell_size / 2
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	_grid.update()


func block(solid: Rect2) -> void:
	var blocked := solid.grow(SHOULDER_ROOM)
	for x in range(_grid.region.position.x, _grid.region.end.x):
		for y in range(_grid.region.position.y, _grid.region.end.y):
			if blocked.has_point(_grid.get_point_position(Vector2i(x, y))):
				_grid.set_point_solid(Vector2i(x, y))


func is_blocked(point: Vector2) -> bool:
	return _grid.is_point_solid(_square_at(point))


func find(from: Vector2, to: Vector2) -> PackedVector2Array:
	var corners := _grid.get_point_path(_square_at(from), _square_at(to))
	# Skip corners we don't need, so people walk in natural straight lines.
	var path := PackedVector2Array()
	var here := from
	for i in range(1, corners.size() - 1):
		if not _is_clear(here, corners[i + 1]):
			path.append(corners[i])
			here = corners[i]
	path.append(to)
	return path


func _is_clear(from: Vector2, to: Vector2) -> bool:
	var steps := int(from.distance_to(to) / (SQUARE / 2.0)) + 1
	for i in range(1, steps + 1):
		if is_blocked(from.lerp(to, float(i) / steps)):
			return false
	return true


func _square_at(point: Vector2) -> Vector2i:
	return Vector2i((point / SQUARE).floor()).clamp(_grid.region.position, _grid.region.end - Vector2i.ONE)
