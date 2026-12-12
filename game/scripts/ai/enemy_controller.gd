extends CharacterBody3D
class_name PeakEnemyController

enum State { IDLE, CHASE, ATTACK, DEAD }

@export var save_id: StringName = &"enemy_patrol_01"
@export var max_health: float = 70.0
@export var detection_radius: float = 20.0
@export var attack_range: float = 1.65
@export var move_speed: float = 2.7
@export var attack_damage: float = 8.0
@export var attack_interval: float = 1.25
@export var gravity: float = 18.0

var health: float = 70.0
var state: State = State.IDLE
var _attack_timer: float = 0.0
var _target: PeakPlayerController

func _ready() -> void:
	health = max_health
	add_to_group("enemies")

func _physics_process(delta: float) -> void:
	if state == State.DEAD:
		return
	_attack_timer = maxf(_attack_timer - delta, 0.0)
	if not is_on_floor():
		velocity.y -= gravity * delta
	_target = _find_player()
	if _target == null:
		state = State.IDLE
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 2.0)
		move_and_slide()
		return
	var offset := _target.global_position - global_position
	offset.y = 0.0
	var distance := offset.length()
	if distance > detection_radius:
		state = State.IDLE
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 2.0)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 2.0)
	elif distance > attack_range:
		state = State.CHASE
		var direction := offset.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		look_at(Vector3(_target.global_position.x, global_position.y, _target.global_position.z), Vector3.UP)
	else:
		state = State.ATTACK
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 3.0)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 3.0)
		if _attack_timer <= 0.0:
			_target.apply_damage(attack_damage)
			_attack_timer = attack_interval
	move_and_slide()

func _find_player() -> PeakPlayerController:
	for candidate in get_tree().get_nodes_in_group("player"):
		if candidate is PeakPlayerController and candidate.health > 0.0:
			return candidate
	return null

func take_damage(amount: float) -> void:
	if state == State.DEAD:
		return
	health = maxf(health - maxf(amount, 0.0), 0.0)
	if health <= 0.0:
		_defeat(true)

func _defeat(reward: bool) -> void:
	state = State.DEAD
	collision_layer = 0
	collision_mask = 0
	visible = false
	set_physics_process(false)
	if reward and _target != null:
		_target.add_item(&"scrap", 2)

func get_save_data() -> Dictionary:
	return {
		"health": health,
		"position": [global_position.x, global_position.y, global_position.z],
		"defeated": state == State.DEAD
	}

func load_save_data(data: Dictionary) -> void:
	var saved_position: Variant = data.get("position", [])
	if saved_position is Array and saved_position.size() == 3:
		global_position = Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
	health = clampf(float(data.get("health", max_health)), 0.0, max_health)
	if bool(data.get("defeated", false)) or health <= 0.0:
		_defeat(false)
	else:
		state = State.IDLE
		velocity = Vector3.ZERO
		visible = true
		collision_layer = 1
		collision_mask = 1
		set_physics_process(true)
