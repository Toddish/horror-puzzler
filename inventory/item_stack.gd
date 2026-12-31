class_name ItemStack
extends RefCounted

var item: ItemData
var count: int


func _init(init_item: ItemData, init_count: int = 1) -> void:
	item = init_item
	count = init_count
