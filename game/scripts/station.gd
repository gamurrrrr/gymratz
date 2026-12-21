class_name Station
extends RefCounted
## Keeps order at one piece of equipment: who is using it, and who is in the queue.

var item: EquipmentData
var queue: Array[Member] = []
var chore: Chore  # a job waiting here, like a sweaty bench
var _users := {}  # spot number -> the member who has it


func _init(equipment: EquipmentData) -> void:
	item = equipment


func level() -> int:
	return GameState.level_of(item)


## True while nobody can start using it, because it's dirty or broken.
func is_blocked() -> bool:
	return chore != null and chore.data.blocks_machine


func has_free_spot() -> bool:
	return _free_spot() >= 0


func is_using(member: Member) -> bool:
	return _users.find_key(member) != null


func someone_using() -> Member:
	return _users.values()[0] if _users else null


## The member gets a free spot if there is one. Otherwise they join the queue.
func join(member: Member) -> void:
	queue.append(member)
	member.station = self
	update()


func leave(member: Member) -> void:
	queue.erase(member)
	var spot: Variant = _users.find_key(member)
	if spot != null:
		_users.erase(spot)
	member.station = null
	update()


## Moves people from the queue into free spots, and shuffles everyone else forward.
func update() -> void:
	while queue and has_free_spot():
		var spot := _free_spot()
		_users[spot] = queue[0]
		queue.pop_front().go_to(item.spots[spot])
	for i in queue.size():
		queue[i].go_to(item.queue_start + item.queue_step * i)


func _free_spot() -> int:
	if is_blocked():
		return -1
	for spot in item.slots[level() - 1]:
		if not _users.has(spot):
			return spot
	return -1
