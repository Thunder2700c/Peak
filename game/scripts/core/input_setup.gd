extends RefCounted
class_name PeakInputSetup

static func install_defaults() -> void:
	_add_key("move_forward", KEY_W)
	_add_key("move_forward", KEY_UP)
	_add_key("move_back", KEY_S)
	_add_key("move_back", KEY_DOWN)
	_add_key("move_left", KEY_A)
	_add_key("move_left", KEY_LEFT)
	_add_key("move_right", KEY_D)
	_add_key("move_right", KEY_RIGHT)
	_add_key("jump", KEY_SPACE)
	_add_key("sprint", KEY_SHIFT)
	_add_key("interact", KEY_E)
	_add_key("fire", KEY_F)
	_add_key("flashlight", KEY_L)
	_add_key("use_medkit", KEY_H)
	_add_key("save_game", KEY_F5)
	_add_key("load_game", KEY_F9)
	_add_key("restart", KEY_R)
	_add_key("pause", KEY_ESCAPE)
	_add_key("vehicle_accelerate", KEY_W)
	_add_key("vehicle_reverse", KEY_S)
	_add_key("vehicle_steer_left", KEY_A)
	_add_key("vehicle_steer_right", KEY_D)
	_add_pad_button("jump", JOY_BUTTON_A)
	_add_pad_button("interact", JOY_BUTTON_X)
	_add_pad_button("fire", JOY_BUTTON_RIGHT_SHOULDER)
	_add_pad_button("flashlight", JOY_BUTTON_Y)
	_add_pad_button("use_medkit", JOY_BUTTON_B)
	_add_pad_button("sprint", JOY_BUTTON_LEFT_STICK)
	_add_pad_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_add_pad_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_add_pad_axis("move_forward", JOY_AXIS_LEFT_Y, -1.0)
	_add_pad_axis("move_back", JOY_AXIS_LEFT_Y, 1.0)
	_add_pad_axis("vehicle_steer_left", JOY_AXIS_LEFT_X, -1.0)
	_add_pad_axis("vehicle_steer_right", JOY_AXIS_LEFT_X, 1.0)
	_add_pad_axis("vehicle_accelerate", JOY_AXIS_LEFT_Y, -1.0)
	_add_pad_axis("vehicle_reverse", JOY_AXIS_LEFT_Y, 1.0)

static func _ensure_action(action: StringName) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.2)

static func _add_key(action: StringName, key: int) -> void:
	_ensure_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not _has_event(action, event):
		InputMap.action_add_event(action, event)

static func _add_pad_button(action: StringName, button: int) -> void:
	_ensure_action(action)
	var event := InputEventJoypadButton.new()
	event.button_index = button
	if not _has_event(action, event):
		InputMap.action_add_event(action, event)

static func _add_pad_axis(action: StringName, axis: int, value: float) -> void:
	_ensure_action(action)
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	if not _has_event(action, event):
		InputMap.action_add_event(action, event)

static func _has_event(action: StringName, candidate: InputEvent) -> bool:
	for existing in InputMap.action_get_events(action):
		if existing.is_match(candidate):
			return true
	return false
