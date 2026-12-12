extends Node
class_name PeakSaveSystem

const SAVE_VERSION: int = 2
const SAVE_PATH: String = "user://peak_save.json"
const TEMP_PATH: String = "user://peak_save.tmp"
const BACKUP_PATH: String = "user://peak_save.bak"

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH)

func save_session(player: PeakPlayerController, collected_pickups: Array[String]) -> bool:
	var payload := {
		"version": SAVE_VERSION,
		"saved_at": Time.get_unix_time_from_system(),
		"player": player.get_save_data(),
		"world": {"collected_pickups": collected_pickups.duplicate()}
	}
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		push_error("PEAK save: could not open temporary file. Error %s" % FileAccess.get_open_error())
		return false
	file.store_string(JSON.stringify(payload))
	file.flush()
	file.close()

	var save_absolute := ProjectSettings.globalize_path(SAVE_PATH)
	var temp_absolute := ProjectSettings.globalize_path(TEMP_PATH)
	var backup_absolute := ProjectSettings.globalize_path(BACKUP_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		if FileAccess.file_exists(BACKUP_PATH):
			var remove_error := DirAccess.remove_absolute(backup_absolute)
			if remove_error != OK:
				push_error("PEAK save: could not remove old backup. Error %s" % remove_error)
				return false
		var backup_error := DirAccess.rename_absolute(save_absolute, backup_absolute)
		if backup_error != OK:
			push_error("PEAK save: could not rotate backup. Error %s" % backup_error)
			return false

	var rename_error := DirAccess.rename_absolute(temp_absolute, save_absolute)
	if rename_error != OK:
		if not FileAccess.file_exists(SAVE_PATH) and FileAccess.file_exists(BACKUP_PATH):
			DirAccess.rename_absolute(backup_absolute, save_absolute)
		push_error("PEAK save: could not commit save file. Error %s" % rename_error)
		return false
	return true

func load_session(player: PeakPlayerController) -> Dictionary:
	var payload: Variant = _read_payload(SAVE_PATH)
	if not _is_compatible_payload(payload):
		payload = _read_payload(BACKUP_PATH)
	if not _is_compatible_payload(payload):
		return {"loaded": false, "collected_pickups": []}
	player.load_save_data(payload["player"])
	var world_data: Dictionary = payload.get("world", {})
	var collected: Variant = world_data.get("collected_pickups", [])
	if not collected is Array:
		collected = []
	return {"loaded": true, "collected_pickups": collected}

func _is_compatible_payload(payload: Variant) -> bool:
	if not payload is Dictionary:
		return false
	if int(payload.get("version", 0)) != SAVE_VERSION:
		return false
	return payload.get("player", null) is Dictionary

func _read_payload(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return null
	var raw := file.get_as_text()
	file.close()
	var parser := JSON.new()
	if parser.parse(raw) != OK:
		push_warning("PEAK save: invalid JSON in %s." % path)
		return null
	return parser.data
