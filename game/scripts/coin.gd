class_name Coin
extends Node2D
## A coin on the floor. It hops out, waits, then flies to you when you're close.

var value := 1
var view := Standee.new()
var player: Player
var _icon := Sprite2D.new()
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
	add_to_group("coins")
	GameState.coins_on_floor += value
	_icon.texture = preload("res://assets/icons/coin.png")
	# Creatine makes coins pop out bigger, so you can see it working.
	var boosted := GameState.boost(SupplementData.Effect.COIN_PAY) > 1.0
	_icon.scale = Vector2.ONE * CharacterRig.ART_SCALE * (1.0 if boosted else 0.75)
	view.add_child(_icon)


## Makes this coin worth more. Used when the floor is already full of coins.
func add_value(extra: int) -> void:
	value += extra
	GameState.coins_on_floor += extra


## Squeak picked it up. The money still counts as "on the floor" until he hands it in.
func take() -> int:
	remove_from_group("coins")
	queue_free()
	return value


func can_be_taken() -> bool:
	return _landed and not is_queued_for_deletion()


func _hop(to: Vector2) -> void:
	var slide := create_tween()
	slide.tween_property(self, "position", to, 0.45)
	slide.tween_callback(func() -> void: _landed = true)
	var jump := create_tween()
	jump.tween_property(_icon, "position:y", -30.0, 0.2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	jump.tween_property(_icon, "position:y", 0.0, 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BOUNCE)


func _physics_process(delta: float) -> void:
	if not _landed:
		return
	var distance := position.distance_to(player.position)
	if distance < GameState.balance.coin_magnet_radius:
		_speed += 900.0 * delta
		position = position.move_toward(player.position, _speed * delta)
		if distance < 12.0:
			GameState.coins_on_floor -= value
			GameState.add_coins(value)
			GameState.count_for_tasks("coin")
			Sound.play("coin")
			PopText.show_at(view.get_parent(), player.view.position + Vector2(0, -80), "+$%d" % value, Palette.YELLOW)
			queue_free()
