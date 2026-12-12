extends Node
class_name PeakSaveSystem

const SAVE_VERSION: int = 1
const SAVE_PATH: String = "user://peak_save.json"
const TEMP_PATH: String = "user://peak_save.tmp"
const BACKUP_PATH: String = "user://peak_save.bak"

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(BACKUP_PATH)

func save_player(player: PeakPlayerController) -> bool:
	var payload := {"version": SAVE_VERSION, "saved_at": Time.get_unix_time_from_system(), "player": player.get_save_data()}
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
	if FileAccess.file_exists(BACKUP_PATH):
		DirAccess.remove_absolute(backup_absolute)
	if FileAccess.file_exists(SAVE_PATH):
		var backup_error := DirAccess.rename_absolute(save_absolute, backup_absolute)
		if backup_error != OK:
			push_error("PEAK save: could not rotate backup. Error %s" % backup_error)
			return false
	var rename_error := DirAccess.rename_absolute(temp_absolute, save_absolute)
	if rename_error != OK:
		if FileAccess.file_exists(BACKUP_PATH):
			DirAccess.rename_absolute(backup_absolute, save_absolute)
		push_error("PEAK save: could not commit save file. Error %s" % rename_error)
		return false
	return true

func load_player(player: PeakPlayerController) -> bool:
	var payload: Variant = _read_payload(SAVE_PATH)
	if payload == null:
		payload = _read_payload(BACKUP_PATH)
	if not payload is Dictionary:
		return false
	if int(payload.get("version", 0)) != SAVE_VERSION:
		push_warning("PEAK save: unsupported save version.")
		return false
	var player_data: Variant = payload.get("player", {})
	if not player_data is Dictionary:
		return false
	player.load_save_data(player_data)
	return true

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
