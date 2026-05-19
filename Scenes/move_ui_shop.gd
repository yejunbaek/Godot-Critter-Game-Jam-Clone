extends Node2D

@onready var battleMenu = get_parent().get_parent().get_parent()

@onready var moveButtons = [
	get_node("ShopMoves/Move1"),
	get_node("ShopMoves/Move2"),
	get_node("ShopMoves/Move3")
]

var selectedMoves = []

func rerollMoves():
	selectedMoves = []
	
	for i in 3:
		var moveSelected = battleMenu.moves.keys().pick_random()
		
		while selectedMoves.has(moveSelected) or battleMenu.moves[moveSelected][1] == "Normal":
			moveSelected = battleMenu.moves.keys().pick_random()
			
		selectedMoves.append(moveSelected)
		
		moveButtons[i].text = moveSelected
