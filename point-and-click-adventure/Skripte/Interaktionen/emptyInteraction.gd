class_name EmptyInteraction extends Interaction

func interact():
	print("i am interacting pickup")
	get_node("Sprite2D").get_node("AnimationPlayer").play("interact")
