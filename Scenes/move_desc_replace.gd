extends Node2D

@onready var moveNameText = get_node("MoveNameText")
@onready var moveDescText = get_node("MoveDescText")
@onready var movePowerText = get_node("PowerText")

@onready var battleMenu = get_parent().get_parent().get_parent().get_parent().get_parent()

var currMove = null
var currMoveName = null
var oldMove = null

func updateUI(moveInfo, moveName):
	if moveInfo == null:
		moveNameText.text = ""
		moveDescText.text = ""
		movePowerText.text = ""
		
	elif moveName == "":
		moveNameText.text = "NO MOVE"
		moveDescText.text = "There's no move in this slot!"
		movePowerText.text = "Power: 0"
		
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
			scale = Vector2(1, 1)
			
			var tween = create_tween()
			tween.tween_property(self, "scale", Vector2(0.9, 0.9), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.play()
