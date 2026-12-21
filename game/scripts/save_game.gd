extends Node
## Saves your progress on this device, and loads it when the game starts.
## In a browser that means inside the browser itself, so each browser (and each
## web address) has its own save. Any script can call "SaveGame.save()".

const VERSION := 1
const SECONDS_BETWEEN_SAVES := 5.0

var path := "user://save.json"
var seconds_away := 0.0  # how long the game was closed
var _started := false  # don't save until the old save has been read
var _countdown := SECONDS_BETWEEN_SAVES


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	# Big moments are saved straight away. Everything else waits for the timer.
	GameState.upgraded.connect(func(_item: UpgradeData) -> void: save.call_deferred())
	GameState.leveled_up.connect(func(_level: int) -> void: save.call_deferred())
	GameState.boost_started.connect(func(_supplement: SupplementData) -> void: save.call_deferred())


func _process(delta: float) -> void:
	_countdown -= delta
	if _countdown <= 0.0:
		save()


func _notification(what: int) -> void:
	# The player is switching apps, changing browser tab, or closing the game.
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST]:
		save()


## Reads the save if there is one. Call this once, before building the gym.
func load_game() -> void:
	seconds_away = 0.0
	_started = true
	for file: String in [path, _backup_path()]:
		var data := _read(file)
		if data:
			GameState.from_save(data.state)
			var saved_at: Variant = data.get("saved_at")
			if saved_at is float:
				seconds_away = maxf(0.0, Time.get_unix_time_from_system() - saved_at)
			return
	if FileAccess.file_exists(path):
		push_warning("The save file could not be read, so this is a new game.")
	GameState.reset()


func save() -> void:
	_countdown = SECONDS_BETWEEN_SAVES
	if not _started:
		return
	# Write to a spare file first. If the power dies halfway, the old save is still fine.
	var spare := path + ".new"
	var file := FileAccess.open(spare, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_string(JSON.stringify({"version": VERSION, "saved_at": Time.get_unix_time_from_system(), "state": GameState.to_save()}))
	file.close()
	if _read(path):
		DirAccess.rename_absolute(path, _backup_path())
	DirAccess.rename_absolute(spare, path)


## Deletes the save. Used by the "Start over" cheat.
func erase() -> void:
	_started = false  # nothing is saved again until the game restarts
	for file: String in [path, _backup_path()]:
		if FileAccess.file_exists(file):
			DirAccess.remove_absolute(file)


func _backup_path() -> String:
	return path + ".old"


# Gives back an empty dictionary if the file is missing or damaged.
func _read(file: String) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(file)) != OK or json.data is not Dictionary:
		return {}
	return json.data if json.data.get("state") is Dictionary else {}
