class_name Interactor
extends RayCast3D


func interact(player: Player) -> void:
	var collider := get_collider() as Interactable
	if collider:
		collider.interact(player)
