extends CanvasLayer
class_name PeakHUD

var _status_label: Label
var _health_label: Label
var _help_label: Label

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	_status_label = Label.new()
	_status_label.position = Vector2(28.0, 22.0)
	_status_label.text = "PEAK  //  FIELD TEST"
	_status_label.add_theme_font_size_override("font_size", 24)
	root.add_child(_status_label)
	_health_label = Label.new()
	_health_label.position = Vector2(28.0, 58.0)
	_health_label.text = "HEALTH  100"
	_health_label.add_theme_font_size_override("font_size", 18)
	root.add_child(_health_label)
	_help_label = Label.new()
	_help_label.anchor_left = 0.0
	_help_label.anchor_top = 1.0
	_help_label.anchor_bottom = 1.0
	_help_label.position = Vector2(28.0, -52.0)
	_help_label.text = "WASD / LEFT STICK  MOVE     MOUSE / RIGHT STICK  LOOK     E  INTERACT     F  FIRE     L  LIGHT"
	_help_label.add_theme_font_size_override("font_size", 13)
	root.add_child(_help_label)

func bind_player(player: PeakPlayerController) -> void:
	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.health, player.max_health)
	_add_action_button("LIGHT", Vector2(-104.0, -190.0), player.toggle_flashlight)
	_add_action_button("USE", Vector2(-104.0, -126.0), player.interact)
	_add_action_button("FIRE", Vector2(-104.0, -62.0), player.fire)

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

func _on_health_changed(current: float, _maximum: float) -> void:
	if is_instance_valid(_health_label):
		_health_label.text = "HEALTH  %03d" % int(ceil(current))
