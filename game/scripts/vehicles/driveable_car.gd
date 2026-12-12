extends CharacterBody3D
class_name PeakDriveableCar

signal vehicle_entered(vehicle: PeakDriveableCar)
signal vehicle_exited
signal speed_changed(speed_kmh: int)

@export_category("Driving")
@export var max_forward_speed: float = 31.0
@export var max_reverse_speed: float = 9.0
@export var engine_acceleration: float = 13.0
@export var service_brake: float = 24.0
@export var coast_deceleration: float = 3.6
@export var steering_rate: float = 1.25
@export var gravity: float = 18.0

var _driver: PeakPlayerController
var _touch_drive: Dictionary = {
	&"accelerate": false,
	&"reverse": false,
	&"steer_left": false,
	&"steer_right": false
}
var _camera_pitch: float = deg_to_rad(-10.0)
var _camera_yaw: float = 0.0
var _wheel_visuals: Array[MeshInstance3D] = []
var _last_speed_display: int = -1
var _camera_touch_index: int = -1

@onready var camera_pivot: Node3D = $CameraPivot
@onready var vehicle_camera: Camera3D = $CameraPivot/VehicleCamera

func _ready() -> void:
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(48.0)
	add_to_group("vehicle_interactables")
	vehicle_camera.current = false
	_build_vehicle_visuals()
	camera_pivot.rotation.x = _camera_pitch

func interact(actor: Node) -> void:
	if _driver != null:
		return
	var player := actor as PeakPlayerController
	if player == null or player.health <= 0.0:
		return
	_driver = player
	player.enter_vehicle(self)
	vehicle_camera.make_current()
	vehicle_entered.emit(self)

func exit_vehicle() -> void:
	if _driver == null:
		return
	var player := _driver
	_driver = null
	for action in _touch_drive:
		_touch_drive[action] = false
	velocity = Vector3.ZERO
	vehicle_camera.current = false
	var exit_position := global_position + global_basis.x * 1.8 + Vector3.UP * 0.1
	player.exit_vehicle(exit_position)
	vehicle_exited.emit()
	_update_speed_display(0)

func set_touch_drive(action: StringName, pressed: bool) -> void:
	if _touch_drive.has(action):
		_touch_drive[action] = pressed

func _physics_process(delta: float) -> void:
	if _driver == null:
		return

	var throttle := maxf(Input.get_action_strength("vehicle_accelerate"), 1.0 if bool(_touch_drive[&"accelerate"]) else 0.0)
	throttle -= maxf(Input.get_action_strength("vehicle_reverse"), 1.0 if bool(_touch_drive[&"reverse"]) else 0.0)
	var steer := maxf(Input.get_action_strength("vehicle_steer_right"), 1.0 if bool(_touch_drive[&"steer_right"]) else 0.0)
	steer -= maxf(Input.get_action_strength("vehicle_steer_left"), 1.0 if bool(_touch_drive[&"steer_left"]) else 0.0)

	var forward := -global_basis.z
	var forward_speed := Vector3(velocity.x, 0.0, velocity.z).dot(forward)
	var target_speed := throttle * (max_forward_speed if throttle >= 0.0 else max_reverse_speed)
	var acceleration := coast_deceleration
	if absf(throttle) > 0.01:
		acceleration = service_brake if absf(forward_speed) > 0.5 and signf(throttle) != signf(forward_speed) else engine_acceleration
	forward_speed = move_toward(forward_speed, target_speed, acceleration * delta)

	var turn_factor := clampf(absf(forward_speed) / 5.0, 0.0, 1.0)
	if absf(forward_speed) > 0.15:
		rotate_y(-steer * steering_rate * turn_factor * signf(forward_speed) * delta)

	forward = -global_basis.z
	velocity.x = forward.x * forward_speed
	velocity.z = forward.z * forward_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.2
	move_and_slide()
	_roll_wheels(forward_speed, delta)
	_update_speed_display(int(round(absf(forward_speed) * 3.6)))

func _process(delta: float) -> void:
	if _driver == null:
		return
	var pads := Input.get_connected_joypads()
	if not pads.is_empty():
		var device_id: int = pads[0]
		var look := Vector2(Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X), Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y))
		if look.length() > 0.16:
			_apply_camera_look(look * Vector2(2.0, 1.6) * delta)

func _unhandled_input(event: InputEvent) -> void:
	if _driver == null:
		return
	if event.is_action_pressed("interact"):
		exit_vehicle()
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_camera_look(event.relative * 0.0022)
	elif event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x > get_viewport().get_visible_rect().size.x * 0.46:
				_camera_touch_index = event.index
		elif event.index == _camera_touch_index:
			_camera_touch_index = -1
	elif event is InputEventScreenDrag and event.index == _camera_touch_index:
		_apply_camera_look(event.relative * 0.0032)

func _apply_camera_look(delta: Vector2) -> void:
	_camera_yaw = clampf(_camera_yaw - delta.x, deg_to_rad(-95.0), deg_to_rad(95.0))
	_camera_pitch = clampf(_camera_pitch - delta.y, deg_to_rad(-32.0), deg_to_rad(8.0))
	camera_pivot.rotation = Vector3(_camera_pitch, _camera_yaw, 0.0)

func _roll_wheels(forward_speed: float, delta: float) -> void:
	var roll := forward_speed * delta / 0.34
	for wheel in _wheel_visuals:
		wheel.rotation.x += roll

func _update_speed_display(speed_kmh: int) -> void:
	if speed_kmh == _last_speed_display:
		return
	_last_speed_display = speed_kmh
	speed_changed.emit(speed_kmh)

func _build_vehicle_visuals() -> void:
	var visuals := Node3D.new()
	visuals.name = "VehicleVisuals"
	add_child(visuals)

	var paint := _make_material(Color("#087b82"), 0.34, 0.68)
	var dark_paint := _make_material(Color("#073c48"), 0.42, 0.56)
	var glass := _make_material(Color(0.055, 0.16, 0.22, 0.82), 0.16, 0.26)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var rubber := _make_material(Color("#151b20"), 0.94, 0.02)
	var alloy := _make_material(Color("#aab9bf"), 0.28, 0.82)
	var trim := _make_material(Color("#1d282e"), 0.52, 0.55)
	var headlight := _make_material(Color("#d9f1ff"), 0.22, 0.1, true)
	var taillight := _make_material(Color("#ff3549"), 0.24, 0.05, true)

	_add_box(visuals, "LowerBody", Vector3(2.0, 0.58, 4.25), Vector3(0, 0.72, 0), paint)
	_add_box(visuals, "Hood", Vector3(1.88, 0.13, 1.35), Vector3(0, 1.055, -1.28), paint)
	_add_box(visuals, "RearDeck", Vector3(1.88, 0.15, 0.78), Vector3(0, 1.03, 1.55), paint)
	_add_box(visuals, "Roof", Vector3(1.57, 0.13, 1.34), Vector3(0, 1.78, 0.26), dark_paint)
	_add_box(visuals, "FrontBumper", Vector3(2.02, 0.2, 0.16), Vector3(0, 0.47, -2.12), trim)
	_add_box(visuals, "RearBumper", Vector3(2.02, 0.2, 0.16), Vector3(0, 0.47, 2.12), trim)
	_add_box(visuals, "FrontGrille", Vector3(0.68, 0.18, 0.035), Vector3(0, 0.69, -2.205), trim)
	_add_box(visuals, "Windshield", Vector3(1.48, 0.55, 0.055), Vector3(0, 1.4, -0.75), glass, Vector3(-15, 0, 0))
	_add_box(visuals, "RearWindow", Vector3(1.45, 0.48, 0.055), Vector3(0, 1.4, 1.0), glass, Vector3(15, 0, 0))
	for side in [-1.0, 1.0]:
		_add_box(visuals, "SideWindow", Vector3(0.055, 0.44, 1.1), Vector3(side * 0.81, 1.43, 0.2), glass)
		_add_box(visuals, "SideSkirt", Vector3(0.12, 0.18, 2.8), Vector3(side * 0.94, 0.48, 0), dark_paint)
		_add_box(visuals, "Mirror", Vector3(0.22, 0.12, 0.2), Vector3(side * 1.02, 1.35, -0.72), trim)
	_add_box(visuals, "FrontLightLeft", Vector3(0.43, 0.16, 0.06), Vector3(-0.66, 0.88, -2.16), headlight)
	_add_box(visuals, "FrontLightRight", Vector3(0.43, 0.16, 0.06), Vector3(0.66, 0.88, -2.16), headlight)
	_add_box(visuals, "RearLightLeft", Vector3(0.5, 0.17, 0.06), Vector3(-0.62, 0.86, 2.16), taillight)
	_add_box(visuals, "RearLightRight", Vector3(0.5, 0.17, 0.06), Vector3(0.62, 0.86, 2.16), taillight)
	_add_box(visuals, "RoofAccent", Vector3(0.055, 0.025, 1.02), Vector3(0, 1.86, 0.26), alloy)

	for side in [-1.0, 1.0]:
		for axle in [-1.38, 1.38]:
			var wheel := MeshInstance3D.new()
			wheel.name = "Wheel_%s_%s" % ["L" if side < 0.0 else "R", "F" if axle < 0.0 else "B"]
			var tire_mesh := CylinderMesh.new()
			tire_mesh.top_radius = 0.35
			tire_mesh.bottom_radius = 0.35
			tire_mesh.height = 0.24
			wheel.mesh = tire_mesh
			wheel.position = Vector3(side * 1.0, 0.39, axle)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = rubber
			visuals.add_child(wheel)
			_wheel_visuals.append(wheel)
			var rim := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.19
			rim_mesh.bottom_radius = 0.19
			rim_mesh.height = 0.25
			rim.mesh = rim_mesh
			rim.position = wheel.position
			rim.rotation.z = PI * 0.5
			rim.material_override = alloy
			visuals.add_child(rim)

func _make_material(color: Color, roughness_value: float, metallic_value: float, emission: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness_value
	material.metallic = metallic_value
	if emission:
		material.emission_enabled = true
		material.emission = color
	return material

func _add_box(parent: Node3D, part_name: String, size: Vector3, at: Vector3, material: Material, rotation_degrees: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = part_name
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = at
	part.rotation_degrees = rotation_degrees
	part.material_override = material
	parent.add_child(part)
	return part
