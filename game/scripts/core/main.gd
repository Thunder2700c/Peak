extends Node3D

@onready var player: PeakPlayerController = $Player
@onready var hud: PeakHUD = $HUD
@onready var save_system: PeakSaveSystem = $SaveSystem

func _ready() -> void:
	PeakInputSetup.install_defaults()
	hud.bind_player(player)
	if save_system.has_save():
		hud.show_status("SAVE RESTORED" if save_system.load_player(player) else "SAVE UNAVAILABLE")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("save_game"):
		hud.show_status("SAVED" if save_system.save_player(player) else "SAVE FAILED")
	elif event.is_action_pressed("load_game"):
		hud.show_status("SAVE RESTORED" if save_system.load_player(player) else "NO VALID SAVE")
