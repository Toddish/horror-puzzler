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
@onready var _collision_shape: CollisionShape3D = $Area3D/CollisionShape3D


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

	var model = item.model
	if model == null:
		return

	var instance = model.instantiate()
	_model_container.add_child(instance)
	if not Engine.is_editor_hint():
		_shape_collision(instance)


func _on_interacted(player: Player) -> void:
	player.inventory.add_item(item, amount)
	queue_free()


func _shape_collision(instance: Node3D) -> void:
	var meshes := instance.find_children("*", "MeshInstance3D", true, false)
	if instance is MeshInstance3D:
		meshes.append(instance)

	var to_shape := _collision_shape.global_transform.affine_inverse()
	var faces := PackedVector3Array()
	for node: Node in meshes:
		var node_instance := node as MeshInstance3D
		if node_instance.mesh:
			faces.append_array(
				to_shape * instance.global_transform * node_instance.mesh.get_faces()
			)

	if faces.is_empty():
		return

	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(faces)
	_collision_shape.shape = shape
