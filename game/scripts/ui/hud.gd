extends CanvasLayer
class_name PeakHUD

var _status_label: Label
var _health_label: Label
var _ammo_label: Label
var _inventory_label: Label
var _retry_button: Button
var _inventory_panel: PanelContainer
var _slot_grid: GridContainer
var _selected_label: Label
var _player: PeakPlayerController
var _selected_slot: int = 0
var _slot_size: float = 76.0
var _touch_panel: PanelContainer
var _vehicle_steer_panel: PanelContainer
var _vehicle_drive_panel: PanelContainer
var _speed_label: Label
var _active_vehicle: PeakDriveableCar

func _ready() -> void:
	_build_hud()

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var info := VBoxContainer.new()
	info.position = Vector2(22, 18)
	info.add_theme_constant_override("separation", 3)
	root.add_child(info)
	_status_label = _label("PEAK  //  SURVIVAL", 19)
	_health_label = _label("HEALTH  100", 17)
	_ammo_label = _label("AMMO  012", 17)
	_inventory_label = _label("PACK  EMPTY", 13)
	info.add_child(_status_label)
	info.add_child(_health_label)
	info.add_child(_ammo_label)
	info.add_child(_inventory_label)

	var help := _label("DRAG LEFT: MOVE     DRAG RIGHT: LOOK", 12)
	help.anchor_left = 0.5
	help.anchor_right = 0.5
	help.anchor_top = 1.0
	help.anchor_bottom = 1.0
	help.position = Vector2(-150, -24)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(help)

	_build_touch_cluster()
	_build_inventory_panel()
	_build_vehicle_controls()


func _build_vehicle_controls() -> void:
	_vehicle_steer_panel = _make_vehicle_panel(true)
	var steer_row := HBoxContainer.new()
	steer_row.add_theme_constant_override("separation", 8)
	_vehicle_steer_panel.add_child(steer_row)
	_add_vehicle_hold_button(steer_row, "LEFT", &"steer_left", Vector2(72, 66))
	_add_vehicle_hold_button(steer_row, "RIGHT", &"steer_right", Vector2(72, 66))

	_vehicle_drive_panel = _make_vehicle_panel(false)
	var drive_row := HBoxContainer.new()
	drive_row.add_theme_constant_override("separation", 7)
	_vehicle_drive_panel.add_child(drive_row)
	_add_vehicle_hold_button(drive_row, "GAS", &"accelerate", Vector2(68, 66))
	_add_vehicle_hold_button(drive_row, "BRAKE", &"reverse", Vector2(68, 66))
	var exit_button := Button.new()
	exit_button.text = "EXIT"
	exit_button.custom_minimum_size = Vector2(68, 66)
	exit_button.add_theme_font_size_override("font_size", 13)
	exit_button.pressed.connect(_exit_active_vehicle)
	drive_row.add_child(exit_button)

	_speed_label = _label("000 KM/H", 22)
	_speed_label.anchor_left = 0.5
	_speed_label.anchor_right = 0.5
	_speed_label.anchor_top = 0.0
	_speed_label.anchor_bottom = 0.0
	_speed_label.position = Vector2(-62, 24)
	_speed_label.visible = false
	add_child(_speed_label)
	_vehicle_steer_panel.visible = false
	_vehicle_drive_panel.visible = false

func _make_vehicle_panel(left_side: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	if left_side:
		panel.anchor_left = 0.0
		panel.anchor_right = 0.0
		panel.offset_left = 12
		panel.offset_right = 174
	else:
		panel.anchor_left = 1.0
		panel.anchor_right = 1.0
		panel.offset_left = -225
		panel.offset_right = -12
	panel.offset_top = -88
	panel.offset_bottom = -12
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.07, 0.64)
	style.border_color = Color(0.35, 0.68, 0.73, 0.76)
	style.set_border_width_all(1)
	style.set_corner_radius_all(16)
	style.content_margin_left = 6
	style.content_margin_right = 6
	style.content_margin_top = 5
	style.content_margin_bottom = 5
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	return panel

func _add_vehicle_hold_button(parent: HBoxContainer, caption: String, action: StringName, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = button_size
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.2, 0.25, 0.9)
	style.border_color = Color(0.42, 0.68, 0.75, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", style)
	var pressed_style := style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.22, 0.42, 0.48, 0.98)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.button_down.connect(func(): _set_vehicle_action(action, true))
	button.button_up.connect(func(): _set_vehicle_action(action, false))
	parent.add_child(button)

func _set_vehicle_action(action: StringName, pressed: bool) -> void:
	if _active_vehicle != null:
		_active_vehicle.set_touch_drive(action, pressed)

func _exit_active_vehicle() -> void:
	if _active_vehicle != null:
		_active_vehicle.exit_vehicle()

func show_vehicle_controls(vehicle: PeakDriveableCar) -> void:
	_active_vehicle = vehicle
	_touch_panel.visible = false
	_inventory_panel.visible = false
	_vehicle_steer_panel.visible = true
	_vehicle_drive_panel.visible = true
	_speed_label.visible = true
	if not vehicle.speed_changed.is_connected(_on_vehicle_speed):
		vehicle.speed_changed.connect(_on_vehicle_speed)
	_on_vehicle_speed(0)
	show_status("DRIVING  //  E TO EXIT")

func hide_vehicle_controls() -> void:
	_active_vehicle = null
	_touch_panel.visible = true
	_vehicle_steer_panel.visible = false
	_vehicle_drive_panel.visible = false
	_speed_label.visible = false
	show_status("ON FOOT")

func _on_vehicle_speed(speed_kmh: int) -> void:
	if is_instance_valid(_speed_label):
		_speed_label.text = "%03d KM/H" % speed_kmh

func _label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.92, 0.95, 0.96))
	label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label

func _build_touch_cluster() -> void:
	var panel := PanelContainer.new()
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -250
	panel.offset_right = -14
	panel.offset_top = -158
	panel.offset_bottom = -12
	panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_touch_panel = panel
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.055, 0.07, 0.48)
	style.set_corner_radius_all(18)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)

	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 7)
	grid.add_theme_constant_override("v_separation", 7)
	panel.add_child(grid)
	_add_touch_button(grid, "JUMP", func(): _player.jump_from_touch())
	_add_touch_button(grid, "FIRE", func(): _player.fire())
	_add_touch_button(grid, "USE", func(): _player.interact())
	_add_touch_button(grid, "MED", func(): _player.use_medkit())
	_add_touch_button(grid, "LIGHT", func(): _player.toggle_flashlight())
	_add_touch_button(grid, "BAG", _toggle_inventory)

func _add_touch_button(parent: GridContainer, caption: String, action: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(68, 58)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.2, 0.25, 0.88)
	style.border_color = Color(0.42, 0.68, 0.75, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", style)
	var pressed_style := style.duplicate() as StyleBoxFlat
	pressed_style.bg_color = Color(0.22, 0.38, 0.43, 0.96)
	button.add_theme_stylebox_override("pressed", pressed_style)
	button.pressed.connect(action)
	parent.add_child(button)

func _build_inventory_panel() -> void:
	_inventory_panel = PanelContainer.new()
	_inventory_panel.anchor_left = 0.5
	_inventory_panel.anchor_right = 0.5
	_inventory_panel.anchor_top = 0.5
	_inventory_panel.anchor_bottom = 0.5
	var viewport_width := get_viewport().get_visible_rect().size.x
	var panel_width := minf(viewport_width * 0.92, 420.0)
	_slot_size = clampf((panel_width - 56.0) / 4.0, 54.0, 76.0)
	_inventory_panel.offset_left = -panel_width * 0.5
	_inventory_panel.offset_right = panel_width * 0.5
	_inventory_panel.offset_top = -150
	_inventory_panel.offset_bottom = 150
	_inventory_panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.045, 0.06, 0.96)
	panel_style.border_color = Color(0.3, 0.58, 0.66, 0.95)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(16)
	panel_style.content_margin_left = 14
	panel_style.content_margin_right = 14
	panel_style.content_margin_top = 12
	panel_style.content_margin_bottom = 12
	_inventory_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_inventory_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_inventory_panel.add_child(column)
	var heading := _label("FIELD PACK  //  8 SLOTS", 18)
	column.add_child(heading)
	_slot_grid = GridContainer.new()
	_slot_grid.columns = 4
	_slot_grid.add_theme_constant_override("h_separation", 8)
	_slot_grid.add_theme_constant_override("v_separation", 8)
	column.add_child(_slot_grid)
	_selected_label = _label("SELECT AN ITEM", 14)
	column.add_child(_selected_label)
	var actions := HBoxContainer.new()
	column.add_child(actions)
	var use_button := Button.new()
	use_button.text = "USE SELECTED"
	use_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	use_button.pressed.connect(_use_selected)
	actions.add_child(use_button)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_button.pressed.connect(_toggle_inventory)
	actions.add_child(close_button)

func bind_player(player: PeakPlayerController) -> void:
	_player = player
	player.health_changed.connect(_on_health_changed)
	player.ammo_changed.connect(_on_ammo_changed)
	player.inventory_changed.connect(_on_inventory_changed)
	player.died.connect(_on_player_died)
	_on_health_changed(player.health, player.max_health)
	_on_ammo_changed(player.inventory.get_count(&"ammo"))
	_on_inventory_changed(player.inventory.get_snapshot())
	_retry_button = Button.new()
	_retry_button.text = "RETRY"
	_retry_button.custom_minimum_size = Vector2(92, 58)
	_retry_button.anchor_left = 0.5
	_retry_button.anchor_right = 0.5
	_retry_button.anchor_top = 0.5
	_retry_button.anchor_bottom = 0.5
	_retry_button.offset_left = -46
	_retry_button.offset_right = 46
	_retry_button.offset_top = 90
	_retry_button.offset_bottom = 148
	_retry_button.visible = false
	_retry_button.pressed.connect(_restart_game)
	add_child(_retry_button)

func show_status(message: String) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = "PEAK  //  " + message

func _on_health_changed(current: float, _maximum: float) -> void:
	if is_instance_valid(_health_label):
		_health_label.text = "HEALTH  %03d" % int(ceil(current))

func _on_ammo_changed(ammo: int) -> void:
	if is_instance_valid(_ammo_label):
		_ammo_label.text = "AMMO  %03d" % ammo

func _on_inventory_changed(items: Dictionary) -> void:
	if not is_instance_valid(_inventory_label):
		return
	var parts: PackedStringArray = []
	for item_id in items:
		parts.append("%s x%d" % [str(item_id).to_upper(), int(items[item_id])])
	_inventory_label.text = "PACK  " + ("  /  ".join(parts) if not parts.is_empty() else "EMPTY")
	_refresh_slots(items)

func _refresh_slots(items: Dictionary) -> void:
	if not is_instance_valid(_slot_grid):
		return
	for child in _slot_grid.get_children():
		child.queue_free()
	var ids: Array[StringName] = _player.inventory.get_item_ids()
	for index in range(8):
		var button := Button.new()
		button.custom_minimum_size = Vector2(_slot_size, 66)
		if index < ids.size():
			var item_id := ids[index]
			button.text = "%s\nx%d" % [String(item_id).to_upper(), int(items.get(String(item_id), 0))]
		else:
			button.text = "EMPTY"
		button.add_theme_font_size_override("font_size", 12)
		var slot_index := index
		button.pressed.connect(func(): _select_slot(slot_index))
		_slot_grid.add_child(button)
	if ids.is_empty():
		_selected_label.text = "NO ITEMS IN PACK"
	elif _selected_slot >= ids.size():
		_selected_slot = 0
	_update_selected_text(ids)

func _select_slot(index: int) -> void:
	_selected_slot = index
	_update_selected_text(_player.inventory.get_item_ids())

func _update_selected_text(ids: Array[StringName]) -> void:
	if ids.is_empty() or _selected_slot >= ids.size():
		_selected_label.text = "SELECT AN ITEM"
		return
	var item_id := ids[_selected_slot]
	_selected_label.text = "SELECTED: %s  |  SLOT %d/8" % [String(item_id).to_upper(), _selected_slot + 1]
	_player.select_inventory_item(item_id)

func _use_selected() -> void:
	if _player == null:
		return
	_player.use_selected_item()

func _toggle_inventory() -> void:
	_inventory_panel.visible = not _inventory_panel.visible
	if _inventory_panel.visible:
		_refresh_slots(_player.inventory.get_snapshot())

func _on_player_died() -> void:
	show_status("YOU ARE DOWN - RETRY OR LOAD SAVE")
	if is_instance_valid(_retry_button):
		_retry_button.visible = true

func _restart_game() -> void:
	get_tree().reload_current_scene()
