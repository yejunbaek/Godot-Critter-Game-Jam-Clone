extends Node2D

@onready var enemyInfoUI = get_parent()
@onready var moveDesc = enemyInfoUI.get_node("MoveDesc")

@onready var moveButtons = [
	get_node("Move1"),
	get_node("Move2"),
	get_node("Move3"),
	get_node("Move4")
]

func updateUI(critterName):
	var critterInfo = moveDesc.enemies[critterName]
	
	for i in 4:
		if critterInfo[0][i] != "":
			moveButtons[i].visible = true
			moveButtons[i].text = critterInfo[0][i]
