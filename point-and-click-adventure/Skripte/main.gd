extends Node2D

@onready var nav2D : NavigationRegion2D = $NavigationRegion2D
@onready var line2D : Line2D = $Line2D
@onready var Player : AnimatedSprite2D = $Player
@onready var interaction_objects: Area2D = $InteractionObjects
@onready var card_info: Control = $UI/CardInfo
@onready var inventory: Node2D = $UI/Inventory
@onready var interaction_box_message: Control = $UI/InteractionBoxMessage
@onready var cursor: Node2D = $UI/Cursor
@export var room_name : String

var navigation_map
enum{IDLE, MOVE, CLIMB, INTERACT}
var interactions: Array

func _ready() -> void:
	for interaction_object in interaction_objects.get_children():
		if interaction_object is Umgebungs_Interaktion:
			interaction_object.interaction_completed.connect(_on_interaction_completed)
	var array_name: String = "interactions_" + room_name
	interactions = Globals.get(array_name)
	update_interactions()

func _on_interaction_completed() -> void:
	update_interactions()

func _unhandled_input(event: InputEvent) -> void:
	if !(event is InputEventMouseButton):
		return
	if Player.state == Player.State.INTERACT:
		return
	navigation_map = nav2D.get_navigation_map()
	
	Player.is_going_to_interact = false
	
	var new_path: PackedVector2Array = NavigationServer2D.map_get_path(
		navigation_map,
		Player.global_position,
		get_global_mouse_position(),
		true
		)
	line2D.clear_points()
	for point in new_path:
		line2D.add_point(line2D.to_local(point))
	
	if(!Player.is_climbing):
		Player.change_state(MOVE)
	else:
		Player.change_state(CLIMB)
	
	Player.set_path(new_path)


func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.get_name() != "PlayerBody":
		return
	Player.is_climbing = true
	if not Player.path.is_empty():
		Player.change_state(Player.State.CLIMB)



func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.get_name() != "PlayerBody":
		return
	Player.is_climbing = false
	if not Player.path.is_empty():
		Player.change_state(Player.State.MOVE)
	else: Player.change_state(Player.State.IDLE)


func _on_interaction_objects_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	var interaction_type = interaction_objects.get_child(shape_idx).interaction_type
	cursor.handle_mouse_interaction_hover(interaction_type)
	
	if !(event is InputEventMouseButton):
		return
	cursor.handle_mouse_interaction_click(interaction_type)
	
	if Player.state == Player.State.INTERACT:
		return
	Player.is_going_to_interact = true
	Player.interactable_object = interaction_objects.get_child(shape_idx)
	Player.interaction_animation = interaction_objects.get_child(shape_idx).player_interaction_animation
	Player.interaction_direction = interaction_objects.get_child(shape_idx).RIGHT
	
	
	match interaction_type:
		Types.InteractionTypes.info: 
			interaction_objects.get_child(shape_idx).InfoCard = card_info
			card_info.set_info_text(
				interaction_objects.get_child(shape_idx).text
			)
			card_info.global_position = interaction_objects.get_child(shape_idx).card_position_2d.get_global_transform_with_canvas().origin
		Types.InteractionTypes.pickUp:
			interaction_objects.get_child(shape_idx).inventory = inventory
		Types.InteractionTypes.item:
			interaction_objects.get_child(shape_idx).inventory = inventory
			interaction_objects.get_child(shape_idx).interaction_box_message = interaction_box_message
			interaction_box_message.global_position = interaction_objects.get_child(shape_idx).info_box_position.get_global_transform_with_canvas().origin
	
	
	var new_path: PackedVector2Array = NavigationServer2D.map_get_path(
		navigation_map,
		Player.global_position,
		interaction_objects.get_child(shape_idx).destination,
		true
		)
	Player.set_path(new_path)


func _on_card_info_closed_dialog() -> void:
	Player.change_state(IDLE)


func _on_interaction_objects_mouse_exited() -> void:
	cursor.handle_mouse_interaction_exit()




func update_interactions():
	for interaction_object in interaction_objects.get_children():
		if interaction_object is Umgebungs_Interaktion:
			if interaction_object.interaction_entry in interactions:
				interaction_object.show()
				interaction_object.set_deferred("disabled", false)
			else:
				interaction_object.hide()
				interaction_object.set_deferred("disabled", true)
