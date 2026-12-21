extends Node
## Plays every sound and song. Any script can call Sound.play("coin").
## The sounds are made by tools/sound/make_sounds.py. Your volume choices are kept
## apart from your save, so starting over doesn't change them.

const FOLDER := "res://assets/sounds/"
const VOICES := 10  # how many sounds can play at the same time
const SHORTEST_GAP := 0.05  # so ten coins at once don't become a loud mess

var path := "user://settings.cfg"
var volumes := {"Music": 0.6, "Sounds": 0.8}
var vibration := true
var use_pounds := false  # show weights in lbs instead of kg

var _voices: Array[AudioStreamPlayer] = []
var _next := 0
var _last_played := {}  # sound name -> when
var _music := AudioStreamPlayer.new()
var _song := ""


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for bus: String in volumes:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = "Sounds"
		add_child(voice)
		_voices.append(voice)
	_music.bus = "Music"
	add_child(_music)
	_load_settings()
	GameState.upgraded.connect(func(_item: UpgradeData) -> void: play("buy"))
	GameState.leveled_up.connect(func(_level: int) -> void:
		play("level_up")
		vibrate(120))
	GameState.boost_started.connect(func(_supplement: SupplementData) -> void: play("boost"))
	GameState.task_completed.connect(func(_reward: int) -> void: play("win"))
	GameState.closer_friends.connect(func(_person: MemberData, _gems: int) -> void: play("win"))


## "wobble" changes the pitch a little each time, so repeats don't get boring.
func play(sound: String, wobble := 0.06) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	if now - _last_played.get(sound, -1.0) < SHORTEST_GAP:
		return
	_last_played[sound] = now
	var voice := _voices[_next]
	_next = (_next + 1) % VOICES
	voice.stream = load(FOLDER + sound + ".wav")
	voice.pitch_scale = randf_range(1.0 - wobble, 1.0 + wobble)
	voice.play()


func play_music(song: String) -> void:
	if song == _song:
		return
	_song = song
	var stream: AudioStreamOggVorbis = load(FOLDER + song + ".ogg")
	stream.loop = true
	_music.stream = stream
	_music.play()


func set_volume(bus: String, volume: float) -> void:
	volumes[bus] = clampf(volume, 0.0, 1.0)
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_volume_linear(index, volumes[bus])
	AudioServer.set_bus_mute(index, volumes[bus] <= 0.0)


func vibrate(milliseconds: int) -> void:
	if vibration:
		Input.vibrate_handheld(milliseconds)


func save_settings() -> void:
	var file := ConfigFile.new()
	for bus: String in volumes:
		file.set_value("volume", bus, volumes[bus])
	file.set_value("phone", "vibration", vibration)
	file.set_value("weights", "pounds", use_pounds)
	file.save(path)


func _load_settings() -> void:
	var file := ConfigFile.new()
	file.load(path)  # a missing file is fine: the normal values are used
	for bus: String in volumes.keys():
		var volume: Variant = file.get_value("volume", bus, volumes[bus])
		set_volume(bus, volume if volume is float else volumes[bus])
	vibration = file.get_value("phone", "vibration", true) == true
	use_pounds = file.get_value("weights", "pounds", false) == true


# Go quiet when the player switches to another tab or app.
func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		AudioServer.set_bus_mute(0, true)
	elif what in [NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED]:
		AudioServer.set_bus_mute(0, false)
