@tool
class_name ItemPickup
extends Node3D

@export var item: ItemData:
	set(value):
		item = value
		if is_node_ready():
			_refresh_model()
@export_range(0, 99, 1) var amount := 1

@onready var _model_container: Node3D = $ModelContainer
@onready var _interactable: Area3D = $Area3D


func _ready() -> void:
	_refresh_model()
	if Engine.is_editor_hint():
		return
	_interactable.interacted.connect(_on_interacted)


func _refresh_model() -> void:
	for child: Node3D in _model_container.get_children():
		child.queue_free()

	if item == null:
		return

	if item.model:
		_model_container.add_child(item.model.instantiate())


func _on_interacted(_player: Player) -> void:
	print("Add to inventory")
	queue_free()
