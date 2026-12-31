class_name InventoryScreen
extends Control

var _player: Player


func _ready() -> void:
	hide()


func setup(player: Player) -> void:
	_player = player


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
