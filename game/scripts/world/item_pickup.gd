extends Area3D
class_name PeakItemPickup

@export var item_id: StringName = &"scrap"
@export_range(1, 99, 1) var amount: int = 1

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	add_to_group("interactables")

func interact(actor: Node) -> void:
	var player := actor as PeakPlayerController
	if player == null:
		return
	var remaining: int = player.add_item(item_id, amount)
	if remaining <= 0:
		queue_free()
	else:
		amount = remaining
