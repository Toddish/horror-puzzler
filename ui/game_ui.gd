class_name GameUI
extends CanvasLayer

@export var player: Player

@onready var hud: Hud = %Hud
@onready var inventory_screen: InventoryScreen = %InventoryScreen


func _ready() -> void:
	hud.setup(player)
	inventory_screen.setup(player)
