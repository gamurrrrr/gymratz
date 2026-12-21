class_name Coin
extends Node2D
## A coin on the floor. It hops out, waits, then flies to you when you're close.

var value := 1
var player: Player
var _landed := false
var _speed := 120.0


static func create(coin_value: int, from: Vector2, to: Vector2, who: Player) -> Coin:
	var coin := Coin.new()
	coin.value = coin_value
	coin.position = from
	coin.player = who
	coin._hop.call_deferred(to)
	return coin


func _ready() -> void:
	var icon := Sprite2D.new()
	icon.name = "Icon"
	icon.texture = preload("res://assets/icons/coin.png")
	icon.scale = Vector2.ONE * CharacterRig.ART_SCALE * 0.75
	add_child(icon)


func _hop(to: Vector2) -> void:
	var icon: Sprite2D = $Icon
	var slide := create_tween()
	slide.tween_property(self, "position", to, 0.45)
	slide.tween_callback(func() -> void: _landed = true)
	var jump := create_tween()
	jump.tween_property(icon, "position:y", -30.0, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	jump.tween_property(icon, "position:y", 0.0, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)


func _physics_process(delta: float) -> void:
	if not _landed:
		return
	var distance := position.distance_to(player.position)
	if distance < GameState.balance.coin_magnet_radius:
		_speed += 900.0 * delta
		position = position.move_toward(player.position, _speed * delta)
		if distance < 12.0:
			GameState.add_coins(value)
			PopText.show_at(get_parent(), player.position + Vector2(0, -80), "+$%d" % value, Palette.YELLOW)
			queue_free()
