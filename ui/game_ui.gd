class_name GameUI
extends CanvasLayer

@export var player: Player

@onready var hud: Hud = %Hud


func _ready() -> void:
	hud.setup(player)
