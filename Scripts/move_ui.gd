extends Node2D

@onready var moveButtons = [
	get_node("Move1"),
	get_node("Move2"),
	get_node("Move3"),
	get_node("Move4")
]

func updateMoveUI(critter):
	for i in 4:
		if critter.moves[i] != "":
			moveButtons[i].text = critter.moves[i]
			moveButtons[i].visible = true
		else:
			moveButtons[i].visible = false
