class_name JadeQuirk
extends Quirk
## Jade "reserves" a machine with her planner while she warms up. Walk up to the
## planner to hand it back, or wait until she remembers it.

func finished_using(where: Station) -> void:
	if where.item.kind != EquipmentData.Kind.CHECK_IN or randf() >= GameState.balance.planner_chance:
		return
	var machine := gym.find_station("squat")
	if machine == null:
		machine = gym.find_station("bench")
	var planner := gym.add_chore("planner", machine.item.spots[0], machine)
	if planner:
		planner.seconds_left = GameState.balance.planner_seconds
		planner.finished.connect(GameState.befriend.bind(member.data))
		PopText.show_at(member.view, Vector2(0, -112), "That one's reserved!", Color.WHITE, 14, 1.5)
