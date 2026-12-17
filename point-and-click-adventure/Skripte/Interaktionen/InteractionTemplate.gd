@abstract
class_name Interaction extends Node

@onready var destination = get_node("Position2D").get_global_position()
@export var player_interaction_animation : String
@export var interaction_type : Types.InteractionTypes
@export var RIGHT : bool

@abstract
func interact()
