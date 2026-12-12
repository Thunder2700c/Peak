extends Area3D
class_name PeakItemPickup

@export var item_id: StringName = &"scrap"
@export var save_id: StringName = &""
@export_range(1, 99, 1) var amount: int = 1

var _collected: bool = false

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	add_to_group("interactables")
	set_collected(_collected)

func interact(actor: Node) -> void:
	if _collected:
		return
	var player := actor as PeakPlayerController
	if player == null:
		return
	var remaining: int = player.add_item(item_id, amount)
	if remaining <= 0:
		set_collected(true)
	else:
		amount = remaining

func set_collected(value: bool) -> void:
	_collected = value
	visible = not value
	monitorable = not value
	collision_layer = 2 if not value else 0

func get_save_data() -> Dictionary:
	return {"amount": amount, "collected": _collected}

func load_save_data(data: Dictionary) -> void:
	amount = clampi(int(data.get("amount", amount)), 0, 99)
	set_collected(bool(data.get("collected", false)) or amount == 0)
