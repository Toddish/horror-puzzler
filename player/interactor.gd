class_name Interactor
extends RayCast3D

signal can_interact(can: bool)


func _physics_process(_delta: float) -> void:
	var interactable = _get_interactable()
	can_interact.emit(!!interactable)


func interact(player: Player) -> void:
	var collider := _get_interactable()
	if collider:
		collider.interact(player)


func _get_interactable() -> Interactable:
	return get_collider() as Interactable
