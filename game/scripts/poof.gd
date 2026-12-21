class_name Poof
extends CPUParticles2D
## A burst of dust (when something new appears) or confetti (for a level-up).
## It cleans itself up when it's done.

static func dust(parent: Node, where: Vector2, size: Vector2) -> void:
	var poof := Poof.new()
	poof.amount = 26
	poof.lifetime = 0.6
	poof.emission_shape = EMISSION_SHAPE_RECTANGLE
	poof.emission_rect_extents = size / 2
	poof.spread = 180.0
	poof.gravity = Vector2(0, -60)
	poof.initial_velocity_min = 20.0
	poof.initial_velocity_max = 70.0
	poof.scale_amount_min = 6.0
	poof.scale_amount_max = 16.0
	poof.color = Color(1, 1, 1, 0.85)
	poof._go(parent, where)


static func confetti(parent: Node, where: Vector2) -> void:
	var poof := Poof.new()
	poof.amount = 90
	poof.lifetime = 2.6
	poof.direction = Vector2.UP
	poof.spread = 60.0
	poof.gravity = Vector2(0, 420)
	poof.initial_velocity_min = 220.0
	poof.initial_velocity_max = 560.0
	poof.angle_max = 360.0
	poof.scale_amount_min = 5.0
	poof.scale_amount_max = 10.0
	var colors := Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	colors.offsets = [0.0, 0.2, 0.4, 0.6, 0.8]
	colors.colors = [Palette.YELLOW, Palette.HOT_PINK, Palette.GREEN, Palette.SKY, Palette.LILAC]
	poof.color_initial_ramp = colors
	poof._go(parent, where)


func _go(parent: Node, where: Vector2) -> void:
	position = where
	z_index = 40
	one_shot = true
	explosiveness = 0.95
	finished.connect(queue_free)
	parent.add_child(self)
	emitting = true
