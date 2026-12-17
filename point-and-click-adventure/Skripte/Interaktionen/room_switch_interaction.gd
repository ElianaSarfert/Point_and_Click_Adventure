class_name RoomSwitch_Interaction extends Interaction


@export var new_room : String


func interact():
	
	print("i am interacting pickup")
	#get_node("Sprite2D").get_node("AnimationPlayer").play("interact")
	get_tree().change_scene_to_file("res://Szenen/Räume/" + new_room + ".tscn")
	#get_tree().change_scene_to_file("res://Szenen/Räume/Szene_2.tscn")
