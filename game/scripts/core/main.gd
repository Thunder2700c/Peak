extends Node3D

@onready var player: PeakPlayerController = $Player
@onready var hud: PeakHUD = $HUD
@onready var save_system: PeakSaveSystem = $SaveSystem

var _collected_pickups: Array[String] = []

func _ready() -> void:
	PeakInputSetup.install_defaults()
	hud.bind_player(player)
	for pickup in get_tree().get_nodes_in_group("interactables"):
		if pickup is PeakItemPickup:
			pickup.collected.connect(_on_pickup_collected)
	if save_system.has_save():
		var result := save_system.load_session(player)
		if result.get("loaded", false):
			_restore_collected_pickups(result.get("collected_pickups", []))
			hud.show_status("SAVE RESTORED")
		else:
			hud.show_status("SAVE UNAVAILABLE")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("save_game"):
		hud.show_status("SAVED" if save_system.save_session(player, _collected_pickups) else "SAVE FAILED")
	elif event.is_action_pressed("load_game"):
		var result := save_system.load_session(player)
		if result.get("loaded", false):
			_restore_collected_pickups(result.get("collected_pickups", []))
			hud.show_status("SAVE RESTORED")
		else:
			hud.show_status("NO VALID SAVE")

func _on_pickup_collected(save_id: StringName) -> void:
	var value := str(save_id)
	if not _collected_pickups.has(value):
		_collected_pickups.append(value)

func _restore_collected_pickups(saved_ids: Variant) -> void:
	if not saved_ids is Array:
		return
	_collected_pickups.clear()
	for saved_id in saved_ids:
		_collected_pickups.append(str(saved_id))
	for pickup in get_tree().get_nodes_in_group("interactables"):
		if pickup is PeakItemPickup and _collected_pickups.has(str(pickup.save_id)):
			pickup.queue_free()
