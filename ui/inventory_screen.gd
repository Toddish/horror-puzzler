class_name InventoryScreen
extends Control

@export var inventory_slot: PackedScene

var _player: Player

@onready var stacks_container: VBoxContainer = %StacksContainer


func _ready() -> void:
	hide()


func setup(player: Player) -> void:
	_player = player
	_player.inventory.changed.connect(_refresh_items)
	_refresh_items()


func _input(event: InputEvent) -> void:
	# In case something else is on top, like the pause menu
	if get_tree().paused and not visible:
		return

	if event.is_action_pressed(&"inventory"):
		if visible:
			close()
		else:
			open()

		get_viewport().set_input_as_handled()


func open() -> void:
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show()


func close() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hide()


func _refresh_items() -> void:
	print("Refreshing")
	var stacks := _player.inventory.get_stacks()
	stacks.sort_custom(
		func(a: ItemStack, b: ItemStack):
			if a.display_name < b.display_name:
				return true

			return false
	)

	for slot: InventorySlot in stacks_container.get_children():
		slot.queue_free()

	for stack: ItemStack in stacks:
		var slot := inventory_slot.instantiate()
		slot.setup(stack.item.display_name, stack.count)
		stacks_container.add_child(slot)
		print("Adding child")
