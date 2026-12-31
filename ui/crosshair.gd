class_name Crosshair
extends Control

@export var radius := 3.0


func _draw() -> void:
	draw_circle(size / 2, radius, Color.GRAY, true)
