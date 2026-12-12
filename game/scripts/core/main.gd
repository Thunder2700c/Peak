extends Node3D

@onready var player: PeakPlayerController = $Player
@onready var hud: PeakHUD = $HUD

func _ready() -> void:
	PeakInputSetup.install_defaults()
	hud.bind_player(player)
