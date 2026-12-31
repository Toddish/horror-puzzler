class_name InventorySlot
extends Button

var _item_name: String
var _item_count: int

@onready var name_label: Label = %NameLabel
@onready var count_label: Label = %CountLabel


func setup(item_name: String, item_amount: int) -> void:
	_item_name = item_name
	_item_count = item_amount


func _ready() -> void:
	name_label.text = _item_name
	count_label.text = str(_item_count)
