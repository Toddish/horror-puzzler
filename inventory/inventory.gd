class_name Inventory
extends Node

var _items: Array[ItemStack] = []


func add_item(item: ItemData, amount: int) -> void:
	var existing_stack: ItemStack
	for stack: ItemStack in _items:
		if stack.item == item:
			existing_stack = stack
			break

	if existing_stack:
		existing_stack.count += amount
	else:
		_items.append(ItemStack.new(item, amount))

	for stack: ItemStack in _items:
		prints(stack.item.display_name, stack.count)
