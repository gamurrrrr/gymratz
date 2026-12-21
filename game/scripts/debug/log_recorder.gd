class_name LogRecorder
extends Logger
## Remembers the game's last 50 log lines, so bug reports can include them.

const KEEP := 50

var _lines: Array[String] = []
var _lock := Mutex.new()  # log lines can arrive from several places at once


func _log_message(message: String, _error: bool) -> void:
	_remember(message.strip_edges())


func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
		_editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
	_remember("ERROR: %s (%s:%d)" % [rationale if rationale else code, file, line])


func recent() -> Array[String]:
	_lock.lock()
	var copy := _lines.duplicate()
	_lock.unlock()
	return copy


func _remember(line: String) -> void:
	_lock.lock()
	_lines.append(line)
	if _lines.size() > KEEP:
		_lines.pop_front()
	_lock.unlock()
