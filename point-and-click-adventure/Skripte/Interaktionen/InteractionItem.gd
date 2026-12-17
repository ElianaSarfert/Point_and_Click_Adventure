class_name Umgebungs_Interaktion extends Node

@onready var destination = get_node("Position2D").get_global_position()
@export var player_interaction_animation : String
@onready var info_box_position : Node2D = $BoxPosition2D
@onready var sprite_2d: Sprite2D = $Sprite2D
var interaction_type = "item"
@export var interaction_entry : String
@export var correct_item : StringName
@export var RIGHT : bool
@export var initial_texture : Texture2D
@export var second_texture : Texture2D
@export var next_interaction_entry : String
var inventory
var interaction_box_message
var interacted_with = false
signal interaction_completed


func _ready() -> void:
	sprite_2d.texture = initial_texture

func interact():
	var active_slot = inventory.get_node("InventoryContainer").active_slot
	var interaction_item_id = ""
	
	if active_slot == null:
		print("Kein Inventar-Slot ausgewählt!")
		return
	else: 
		if Globals.inventory_content.get(active_slot.get_index()) == null:
			print("Der ausgewählte Slot ist leer!")
			return
		interaction_item_id = Globals.inventory_content.get(active_slot.get_index()).item_id
	
	print(interaction_item_id)
	
	var interaction_message = ""
	
	print(correct_item)
	
	if interaction_item_id == correct_item:
		get_node("Sprite2D").get_node("AnimationPlayer").play("right_animation")
		inventory.get_node("InventoryContainer").remove_item()
		interacted_with = true
	else:
		get_node("Sprite2D").get_node("AnimationPlayer").play("wrong_animation")
	
	if interaction_item_id in ItemInteractionDescription.ItemInteractiionMessages[interaction_entry]:
		interaction_message = ItemInteractionDescription.ItemInteractiionMessages[interaction_entry][interaction_item_id]
	else :
		interaction_message = ItemInteractionDescription.ItemInteractiionMessages[interaction_entry]["default"]
	
	interaction_box_message.set_info_text("[center]" + interaction_message + "[/center]")

	# UNVERÄNDERT, falls deine Funktion toggle() heißt
	interaction_box_message.toggle(true)


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"right_animation":
		var array_name: String = "interactions_" + self.get_parent().get_parent().room_name
		var interactions: Array = Globals.get(array_name)
		if interaction_entry in interactions:
			var index: int = interactions.find(interaction_entry)
			if index != -1:
				interactions.set(index, next_interaction_entry)
				interaction_completed.emit()
