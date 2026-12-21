class_name MembersMenu
extends GameMenu
## Everyone who trains here, and how good a friend you are to each of them.

const HEARTS := 4


func _init() -> void:
	super("MEMBERS")


func build_list() -> void:
	var people := GameState.regulars.duplicate()
	people.sort_custom(func(a: MemberData, b: MemberData) -> bool: return a.arrives_at_level < b.arrives_at_level)
	for person: MemberData in people:
		var face: Texture2D = load("res://assets/characters/%s/head.png" % person.looks[0])
		if person.arrives_at_level > GameState.gym_level:
			var hidden := Ui.label("Gym Lv %d" % person.arrives_at_level, 14, Color(Palette.INK, 0.7))
			hidden.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			var card := add_card(face, "???", "Someone new will join at a higher gym level.", hidden)
			card.get_child(0).get_child(0).modulate = Palette.INK  # just a dark shape
		else:
			add_card(face, person.display_name, "%s\n%s\n%s" % [person.bio, person.habit, _next_heart(person)], _hearts(person))
	var hint := Ui.panel(Palette.CREAM, 18, 12)
	hint.add_child(_wrapped("Help regulars with their problems to earn hearts. Each new heart gives you gems, and they pay %d%% more." % roundi(GameState.balance.heart_pay * 100), 13, Palette.INK))
	list.add_child(hint)


func _next_heart(person: MemberData) -> String:
	var have := GameState.hearts(person)
	if have >= HEARTS:
		return "Best gym buddies!"
	return "Helped %d of %d times for the next heart" % [GameState.helps_for(person.id), GameState.balance.hearts_need[have - 1]]


func _hearts(person: MemberData) -> Control:
	var row := Ui.row(0)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in HEARTS:
		var heart := Ui.icon("heart", 26)
		if i >= GameState.hearts(person):
			heart.modulate = Color(Palette.INK, 0.25)
		row.add_child(heart)
	return row
