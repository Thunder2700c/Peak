extends RefCounted
class_name PeakInventory

var max_slots: int = 8
var _stacks: Dictionary = {}

func add_item(item_id: StringName, amount: int, stack_limit: int = 99) -> int:
	if item_id.is_empty() or amount <= 0:
		return maxi(amount, 0)
	var current: int = int(_stacks.get(item_id, 0))
	if current == 0 and _stacks.size() >= max_slots:
		return amount
	var accepted: int = mini(amount, maxi(stack_limit - current, 0))
	if accepted <= 0:
		return amount
	_stacks[item_id] = current + accepted
	return amount - accepted

func remove_item(item_id: StringName, amount: int = 1) -> bool:
	if amount <= 0:
		return false
	var current: int = int(_stacks.get(item_id, 0))
	if current < amount:
		return false
	var remaining := current - amount
	if remaining == 0:
		_stacks.erase(item_id)
	else:
		_stacks[item_id] = remaining
	return true

func get_count(item_id: StringName) -> int:
	return int(_stacks.get(item_id, 0))

func get_used_slots() -> int:
	return _stacks.size()

func get_item_ids() -> Array[StringName]:
	var result: Array[StringName] = []
	for item_id in _stacks:
		result.append(StringName(str(item_id)))
	result.sort()
	return result

func get_snapshot() -> Dictionary:
	var snapshot: Dictionary = {}
	for item_id in _stacks:
		snapshot[String(item_id)] = int(_stacks[item_id])
	return snapshot

func restore(snapshot: Dictionary) -> bool:
	var restored: Dictionary = {}
	for key in snapshot:
		var item_id := StringName(str(key))
		var amount := int(snapshot[key])
		if item_id.is_empty() or amount <= 0:
			continue
		if restored.size() >= max_slots:
			return false
		restored[item_id] = mini(amount, 999)
	_stacks = restored
	return true
