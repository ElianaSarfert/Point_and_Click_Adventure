class_name PickUp_Interaction extends Interaction

@onready var texture = get_node("Sprite2D").get_texture()
@export var item: Item
var inventory
@export var pickup_id: StringName

func _ready() -> void:
	if pickup_id in Globals.collected_items:
		queue_free()


func interact():
	print("i am interacting pickup")
	inventory.get_node("InventoryContainer").add_item(item)
	inventory.get_node("BackPackButton").button_pressed = true
	if pickup_id not in Globals.collected_items:
		Globals.collected_items.append(pickup_id)

	queue_free()
