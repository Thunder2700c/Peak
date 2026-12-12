extends CanvasLayer
class_name PeakHUD

var _status_label: Label
var _health_label: Label
var _ammo_label: Label
var _inventory_label: Label
var _help_label: Label
var _retry_button: Button

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_status_label = Label.new()
	_status_label.position = Vector2(28.0, 22.0)
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_status_label.text = "PEAK  //  SURVIVAL TEST"
	_status_label.add_theme_font_size_override("font_size", 24)
	root.add_child(_status_label)
	_health_label = Label.new()
	_health_label.position = Vector2(28.0, 58.0)
	_health_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_health_label.text = "HEALTH  100"
	_health_label.add_theme_font_size_override("font_size", 18)
	root.add_child(_health_label)
	_ammo_label = Label.new()
	_ammo_label.position = Vector2(28.0, 86.0)
	_ammo_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ammo_label.text = "AMMO  012"
	_ammo_label.add_theme_font_size_override("font_size", 18)
	root.add_child(_ammo_label)
	_inventory_label = Label.new()
	_inventory_label.position = Vector2(28.0, 114.0)
	_inventory_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_inventory_label.text = "PACK  EMPTY"
	_inventory_label.add_theme_font_size_override("font_size", 15)
	root.add_child(_inventory_label)
	_help_label = Label.new()
	_help_label.anchor_left = 0.0
	_help_label.anchor_top = 1.0
	_help_label.anchor_bottom = 1.0
	_help_label.position = Vector2(28.0, -48.0)
	_help_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_help_label.text = "WASD / LEFT STICK MOVE   MOUSE / RIGHT STICK LOOK   E USE   F FIRE   H MEDKIT   F5 SAVE"
	_help_label.add_theme_font_size_override("font_size", 13)
	root.add_child(_help_label)

func bind_player(player: PeakPlayerController) -> void:
	player.health_changed.connect(_on_health_changed)
	player.ammo_changed.connect(_on_ammo_changed)
	player.inventory_changed.connect(_on_inventory_changed)
	player.died.connect(_on_player_died)
	_on_health_changed(player.health, player.max_health)
	_on_ammo_changed(player.inventory.get_count(&"ammo"))
	_on_inventory_changed(player.inventory.get_snapshot())
	_add_action_button("JUMP", Vector2(-104.0, -318.0), player.jump_from_touch)
	_add_action_button("MED", Vector2(-104.0, -252.0), player.use_medkit)
	_add_action_button("LIGHT", Vector2(-104.0, -186.0), player.toggle_flashlight)
	_add_action_button("USE", Vector2(-104.0, -120.0), player.interact)
	_add_action_button("FIRE", Vector2(-104.0, -54.0), player.fire)
	_retry_button = Button.new()
	_retry_button.text = "RETRY"
	_retry_button.custom_minimum_size = Vector2(76.0, 54.0)
	_retry_button.anchor_left = 1.0
	_retry_button.anchor_right = 1.0
	_retry_button.anchor_top = 1.0
	_retry_button.anchor_bottom = 1.0
	_retry_button.offset_left = -190.0
	_retry_button.offset_right = -114.0
	_retry_button.offset_top = -54.0
	_retry_button.offset_bottom = 0.0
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

func _add_action_button(caption: String, offset: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(76.0, 54.0)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x - 76.0
	button.offset_right = offset.x
	button.offset_top = offset.y - 54.0
	button.offset_bottom = offset.y
	button.add_theme_font_size_override("font_size", 14)
	button.pressed.connect(callback)
	add_child(button)

func _on_player_died() -> void:
	show_status("YOU ARE DOWN - RETRY OR LOAD SAVE")
	if is_instance_valid(_retry_button):
		_retry_button.visible = true

func _restart_game() -> void:
	get_tree().reload_current_scene()
