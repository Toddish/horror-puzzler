class_name Hud
extends Control

@onready var crosshair: Crosshair = %Crosshair


func setup(player: Player) -> void:
	player.interactor.can_interact.connect(_on_can_interact)


func _on_can_interact(can: bool) -> void:
	crosshair.focused = can
