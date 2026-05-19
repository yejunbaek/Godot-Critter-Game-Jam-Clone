extends Node2D

@onready var moveNameText = get_node("MoveNameText")
@onready var moveDescText = get_node("MoveDescText")
@onready var movePowerText = get_node("PowerText")

@onready var battleMenu = get_parent().get_parent().get_parent().get_parent().get_parent()

var oldMove = null
var oldMoveName = null

func updateUI(moveInfo, moveName):
	if moveInfo == null:
		moveNameText.text = ""
		moveDescText.text = ""
		movePowerText.text = ""
		
	else:
		moveNameText.text = moveName
		moveDescText.text = moveInfo[4]
		
		var power = 0
		
		for effect in moveInfo[0]:
			if effect[0] == "damage":
				power = effect[1] * 10
		
		movePowerText.text = "Power: " + str(power)
		
		if moveInfo != oldMove:
			oldMove = moveInfo
			oldMoveName = moveName
			scale = Vector2(0.9, 0.9)
			
			var tween = create_tween()
			tween.tween_property(self, "scale", Vector2(0.8, 0.8), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.play()
