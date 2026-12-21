class_name Iso
## Turns floor plan spots into screen spots, and back.
## The game does its thinking on a simple flat floor plan (450 wide, 800 deep).
## Only the picture is diagonal, so walking, queues and paths stay easy to work out.

## One step right on the plan goes right and down on screen. One step down goes left and down.
## These numbers match the camera in tools/art/models.js. Change both together.
const PLAN := Transform2D(Vector2(0.70711, 0.42151), Vector2(-0.70711, 0.42151), Vector2.ZERO)


static func to_screen(spot: Vector2) -> Vector2:
	return PLAN * spot


static func to_floor(point: Vector2) -> Vector2:
	return PLAN.affine_inverse() * point


## Which way to walk on the plan, so that pushing the stick up moves you up the screen.
static func walk_direction(push: Vector2) -> Vector2:
	return to_floor(push).normalized() * push.length()


## The four corners of a floor plan box, as they look on screen.
static func corners(box: Rect2) -> PackedVector2Array:
	return PLAN * PackedVector2Array([box.position, Vector2(box.end.x, box.position.y), box.end, Vector2(box.position.x, box.end.y)])
