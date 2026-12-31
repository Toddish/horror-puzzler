class_name Inventory
extends Node

signal changed

var _stacks: Array[ItemStack] = []


func add_item(item: ItemData, amount: int) -> void:
	var existing_stack: ItemStack
	for stack: ItemStack in _stacks:
		if stack.item == item:
			existing_stack = stack
			break

	if existing_stack:
		existing_stack.count += amount
	else:
		_stacks.append(ItemStack.new(item, amount))

	changed.emit()


func get_stacks() -> Array[ItemStack]:
	return _stacks.duplicate()
