class_name Crosshair
extends Control

@export var radius := 3.0
@export_color_no_alpha var color := Color.DIM_GRAY
@export var focused_radius := 4.0
@export_color_no_alpha var focused_color := Color.WHITE

var focused := false:
	set(value):
		focused = value
		queue_redraw()


func _draw() -> void:
	var draw_raduis = radius if not focused else focused_radius
	var draw_color = color if not focused else focused_color
	draw_circle(size / 2, draw_raduis, draw_color, true)
