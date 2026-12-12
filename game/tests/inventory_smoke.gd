extends SceneTree

func _initialize() -> void:
	var inventory := PeakInventory.new()
	assert(inventory.add_item(&"ammo", 12) == 0)
	assert(inventory.get_count(&"ammo") == 12)
	assert(inventory.remove_item(&"ammo", 5))
	assert(inventory.get_count(&"ammo") == 7)
	assert(not inventory.remove_item(&"ammo", 8))
	var restored := PeakInventory.new()
	assert(restored.restore(inventory.get_snapshot()))
	assert(restored.get_count(&"ammo") == 7)
	assert(restored.add_item(&"medkit", 1) == 0)
	assert(restored.get_used_slots() == 2)
	print("PEAK inventory smoke checks passed.")
	quit(0)
