extends SceneTree

func _initialize() -> void:
	_run_test.call_deferred()

func _run_test() -> void:
	var packed_scene := load("res://game/scenes/vehicles/driveable_car.tscn") as PackedScene
	assert(packed_scene != null, "Driveable car scene failed to load")
	var car := packed_scene.instantiate()
	root.add_child(car)
	await process_frame
	assert(car is PeakDriveableCar, "Vehicle scene root must use PeakDriveableCar")
	assert(car.is_in_group("vehicle_interactables"), "Vehicle must be discoverable by player interaction")
	assert(car.has_node("CameraPivot/VehicleCamera"), "Vehicle must contain its chase camera")
	assert(car.has_method("set_touch_drive"), "Vehicle must expose mobile driving inputs")
	print("Vehicle smoke test passed: scene, interaction group, chase camera and touch controls.")
	quit()
