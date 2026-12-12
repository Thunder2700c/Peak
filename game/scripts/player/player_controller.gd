extends CharacterBody3D
class_name PeakPlayerController

signal health_changed(current: float, maximum: float)
signal flashlight_changed(is_on: bool)
signal inventory_changed(items: Dictionary)
signal ammo_changed(ammo: int)
signal died

@export_category("Movement")
@export var walk_speed: float = 4.8
@export var sprint_speed: float = 7.0
@export var ground_acceleration: float = 18.0
@export var air_acceleration: float = 5.0
@export var jump_velocity: float = 4.8
@export var gravity: float = 15.0
@export_category("Look")
@export var mouse_sensitivity: float = 0.0022
@export var touch_sensitivity: float = 0.0032
@export var gamepad_look_speed: float = 2.4
@export var max_pitch_degrees: float = 85.0
@export_category("Survival")
@export var max_health: float = 100.0
@export var medkit_heal: float = 40.0
@export var fire_interval: float = 0.32
@export var weapon_damage: float = 25.0

var health: float = 100.0
var flashlight_on: bool = false
var inventory := PeakInventory.new()
var _move_touch_index: int = -1
var _look_touch_index: int = -1
var _move_touch_origin: Vector2 = Vector2.ZERO
var _fire_cooldown: float = 0.0
var selected_item: StringName = &""
var _driving_vehicle: PeakDriveableCar

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var interaction_ray: RayCast3D = $Head/Camera3D/InteractionRay

func _ready() -> void:
	health = max_health
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(48.0)
	add_to_group("player")
	inventory.add_item(&"ammo", 12)
	inventory.add_item(&"medkit", 1)
	inventory_changed.emit(inventory.get_snapshot())
	ammo_changed.emit(inventory.get_count(&"ammo"))
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative, mouse_sensitivity)
	elif event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		if event.index == _move_touch_index:
			_update_touch_move(event.position)
		elif event.index == _look_touch_index:
			_apply_look(event.relative, touch_sensitivity)
	elif event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("flashlight"):
		toggle_flashlight()
	elif event.is_action_pressed("interact"):
		interact()
	elif event.is_action_pressed("fire"):
		fire()
	elif event.is_action_pressed("use_medkit"):
		use_medkit()

func _process(delta: float) -> void:
	_fire_cooldown = maxf(_fire_cooldown - delta, 0.0)
	var pads := Input.get_connected_joypads()
	if not pads.is_empty():
		var device_id: int = pads[0]
		var look := Vector2(Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X), Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y))
		if look.length() > 0.16:
			_apply_look(look * gamepad_look_speed * delta / touch_sensitivity, touch_sensitivity)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var wish_direction := global_basis * Vector3(input_vector.x, 0.0, input_vector.y)
	wish_direction.y = 0.0
	wish_direction = wish_direction.normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	var acceleration := ground_acceleration if is_on_floor() else air_acceleration
	var target := wish_direction * speed
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
	move_and_slide()

func _apply_look(delta: Vector2, sensitivity: float) -> void:
	rotate_y(-delta.x * sensitivity)
	var pitch := head.rotation.x - delta.y * sensitivity
	head.rotation.x = clampf(pitch, deg_to_rad(-max_pitch_degrees), deg_to_rad(max_pitch_degrees))

func toggle_flashlight() -> void:
	if health <= 0.0:
		return
	flashlight_on = not flashlight_on
	flashlight.visible = flashlight_on
	flashlight_changed.emit(flashlight_on)

func interact() -> void:
	if health <= 0.0:
		return
	var nearest_vehicle: PeakDriveableCar
	var nearest_distance: float = 4.5
	for candidate in get_tree().get_nodes_in_group("vehicle_interactables"):
		if candidate is PeakDriveableCar:
			var distance := global_position.distance_to(candidate.global_position)
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_vehicle = candidate
	if nearest_vehicle != null:
		nearest_vehicle.interact(self)
		return
	if not interaction_ray.is_colliding():
		return
	var target: Object = interaction_ray.get_collider()
	if target != null and target.has_method("interact"):
		target.call("interact", self)

func enter_vehicle(vehicle: PeakDriveableCar) -> void:
	if health <= 0.0 or _driving_vehicle != null:
		return
	_driving_vehicle = vehicle
	_release_touch_move()
	visible = false
	collision_layer = 0
	collision_mask = 0
	velocity = Vector3.ZERO
	camera.current = false
	set_physics_process(false)
	set_process(false)
	set_process_unhandled_input(false)

func exit_vehicle(exit_position: Vector3) -> void:
	_driving_vehicle = null
	global_position = exit_position
	velocity = Vector3.ZERO
	visible = true
	collision_layer = 1
	collision_mask = 1
	set_physics_process(health > 0.0)
	set_process(health > 0.0)
	set_process_unhandled_input(health > 0.0)
	camera.make_current()

func fire() -> void:
	if _fire_cooldown > 0.0 or health <= 0.0:
		return
	if not inventory.remove_item(&"ammo", 1):
		_inventory_updated()
		return
	_fire_cooldown = fire_interval
	if has_node("Head/Camera3D/WeaponView"):
		get_node("Head/Camera3D/WeaponView").call("play_fire")
	_inventory_updated()
	if not interaction_ray.is_colliding():
		return
	var target: Object = interaction_ray.get_collider()
	if target != null and target.has_method("take_damage"):
		target.call("take_damage", weapon_damage)

func use_medkit() -> bool:
	if health <= 0.0 or health >= max_health or not inventory.remove_item(&"medkit", 1):
		return false
	heal(medkit_heal)
	_inventory_updated()
	return true

func select_inventory_item(item_id: StringName) -> void:
	selected_item = item_id

func use_selected_item() -> bool:
	if selected_item == &"medkit":
		return use_medkit()
	return false

func add_item(item_id: StringName, amount: int) -> int:
	var remaining := inventory.add_item(item_id, amount)
	_inventory_updated()
	return remaining

func apply_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health = clampf(health - maxf(amount, 0.0), 0.0, max_health)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		if _driving_vehicle != null:
			_driving_vehicle.exit_vehicle()
		set_physics_process(false)
		set_process(false)
		set_process_unhandled_input(false)
		died.emit()

func heal(amount: float) -> void:
	health = clampf(health + maxf(amount, 0.0), 0.0, max_health)
	health_changed.emit(health, max_health)

func jump_from_touch() -> void:
	if is_on_floor() and health > 0.0:
		velocity.y = jump_velocity

func _inventory_updated() -> void:
	inventory_changed.emit(inventory.get_snapshot())
	ammo_changed.emit(inventory.get_count(&"ammo"))

func get_save_data() -> Dictionary:
	return {
		"position": [global_position.x, global_position.y, global_position.z],
		"health": health,
		"flashlight_on": flashlight_on,
		"inventory": inventory.get_snapshot()
	}

func load_save_data(data: Dictionary) -> void:
	var saved_position: Variant = data.get("position", [])
	if saved_position is Array and saved_position.size() == 3:
		global_position = Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
	health = clampf(float(data.get("health", max_health)), 0.0, max_health)
	flashlight_on = bool(data.get("flashlight_on", false))
	flashlight.visible = flashlight_on
	var saved_inventory: Variant = data.get("inventory", {})
	if saved_inventory is Dictionary:
		inventory.restore(saved_inventory)
	health_changed.emit(health, max_health)
	_inventory_updated()
	set_physics_process(health > 0.0)
	set_process_unhandled_input(health > 0.0)
	if health <= 0.0:
		died.emit()

func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if event.position.x < get_viewport().get_visible_rect().size.x * 0.46 and _move_touch_index == -1:
			_move_touch_index = event.index
			_move_touch_origin = event.position
			_update_touch_move(event.position)
		elif _look_touch_index == -1:
			_look_touch_index = event.index
	else:
		if event.index == _move_touch_index:
			_move_touch_index = -1
			_release_touch_move()
		elif event.index == _look_touch_index:
			_look_touch_index = -1

func _update_touch_move(position: Vector2) -> void:
	var offset := (position - _move_touch_origin) / 78.0
	var x := clampf(offset.x, -1.0, 1.0)
	var y := clampf(offset.y, -1.0, 1.0)
	_set_touch_action("move_left", maxf(-x, 0.0))
	_set_touch_action("move_right", maxf(x, 0.0))
	_set_touch_action("move_forward", maxf(-y, 0.0))
	_set_touch_action("move_back", maxf(y, 0.0))

func _set_touch_action(action: StringName, strength: float) -> void:
	if strength > 0.12:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)

func _release_touch_move() -> void:
	for action in ["move_left", "move_right", "move_forward", "move_back"]:
		Input.action_release(action)
