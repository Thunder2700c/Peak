extends Node3D

@onready var player: PeakPlayerController = $Player
@onready var hud: PeakHUD = $HUD
@onready var save_system: PeakSaveSystem = $SaveSystem
@onready var driveable_car: PeakDriveableCar = $DriveableCar

func _ready() -> void:
	PeakInputSetup.install_defaults()
	hud.bind_player(player)
	driveable_car.vehicle_entered.connect(hud.show_vehicle_controls)
	driveable_car.vehicle_exited.connect(hud.hide_vehicle_controls)
	if save_system.has_save():
		var result := save_system.load_session(player)
		if result.get("loaded", false):
			_restore_world_state(result.get("world", {}))
			hud.show_status("SAVE RESTORED")
		else:
			hud.show_status("SAVE UNAVAILABLE")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("save_game"):
		var saved := save_system.save_session(player, _get_pickup_states(), _get_enemy_states())
		hud.show_status("SAVED" if saved else "SAVE FAILED")
	elif event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
	elif event.is_action_pressed("load_game"):
		var result := save_system.load_session(player)
		if result.get("loaded", false):
			_restore_world_state(result.get("world", {}))
			hud.show_status("SAVE RESTORED")
		else:
			hud.show_status("NO VALID SAVE")

func _get_pickup_states() -> Dictionary:
	var states: Dictionary = {}
	for pickup in get_tree().get_nodes_in_group("interactables"):
		if pickup is PeakItemPickup and not pickup.save_id.is_empty():
			states[str(pickup.save_id)] = pickup.get_save_data()
	return states

func _get_enemy_states() -> Dictionary:
	var states: Dictionary = {}
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is PeakEnemyController and not enemy.save_id.is_empty():
			states[str(enemy.save_id)] = enemy.get_save_data()
	return states

func _restore_world_state(world_data: Variant) -> void:
	if not world_data is Dictionary:
		return
	var pickup_states: Variant = world_data.get("pickups", {})
	if pickup_states is Dictionary:
		for pickup in get_tree().get_nodes_in_group("interactables"):
			if pickup is PeakItemPickup:
				var pickup_data: Variant = pickup_states.get(str(pickup.save_id), null)
				if pickup_data is Dictionary:
					pickup.load_save_data(pickup_data)
	var enemy_states: Variant = world_data.get("enemies", {})
	if enemy_states is Dictionary:
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if enemy is PeakEnemyController:
				var enemy_data: Variant = enemy_states.get(str(enemy.save_id), null)
				if enemy_data is Dictionary:
					enemy.load_save_data(enemy_data)
