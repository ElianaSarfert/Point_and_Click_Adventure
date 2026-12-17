class_name Info_Interaction extends Interaction

@onready var card_position_2d: Node2D = $CardPosition2D
@export var text = "lksfdgjoaipdjgioj daosjiogj oaijgioea jaeijgiaejg ioaje giopa jagijr gioae"
var InfoCard

func interact():
	print("I AM INTERACTING")
#	get_node("Sprite2D").get_node("AnimationPlayer").play("interact")
	InfoCard.toggle(true)
