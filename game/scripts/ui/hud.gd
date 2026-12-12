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

func _on_health_changed(current: float, _maximum: float) -> void:
	if is_instance_valid(_health_label):
		_health_label.text = "HEALTH  %03d" % int(ceil(current))
