extends Area3D
class_name PeakItemPickup

signal collected(save_id: StringName)

@export var item_id: StringName = &"scrap"
@export var save_id: StringName = &""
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
		if not save_id.is_empty():
			collected.emit(save_id)
		queue_free()
	else:
		amount = remaining
