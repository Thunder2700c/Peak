extends SceneTree

var failures: int = 0
var compiled: int = 0

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var shader_paths := _find_shaders("res://game/shaders")
	if shader_paths.is_empty():
		push_error("No game shaders found.")
		quit(1)
		return
	for path in shader_paths:
		var shader := load(path) as Shader
		if shader == null:
			failures += 1
			push_error("Could not load shader: %s" % path)
			continue
		shader.get_shader_uniform_list()
		compiled += 1
		print("Loaded shader resource: %s" % path)
	await process_frame
	print("Shader resources loaded: %d, failures: %d" % [compiled, failures])
	quit(1 if failures > 0 else 0)

func _find_shaders(directory: String) -> PackedStringArray:
	var found := PackedStringArray()
	for file_name in DirAccess.get_files_at(directory):
		if file_name.get_extension() == "gdshader":
			found.append(directory.path_join(file_name))
	for subdirectory in DirAccess.get_directories_at(directory):
		if not subdirectory.begins_with("."):
			found.append_array(_find_shaders(directory.path_join(subdirectory)))
	return found
