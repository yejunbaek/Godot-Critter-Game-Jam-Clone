extends Button

@onready var shopMoves = get_parent()
@onready var shopMoveDesc = shopMoves.get_node("MoveDesc")
@onready var moveUI = shopMoves.get_parent()
@onready var replaceMove = moveUI.get_node("ReplaceMove")
@onready var confirmMove = moveUI.get_node("ConfirmMove")
@onready var replaceMoveDesc = replaceMove.get_node("MoveDesc")
@onready var battleMenu = moveUI.get_parent().get_parent().get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")

@onready var moveButtons = [
	replaceMove.get_node("Move1"),
	replaceMove.get_node("Move2"),
	replaceMove.get_node("Move3"),
	replaceMove.get_node("Move4")
]

func _on_pressed() -> void:
	if shopMoveDesc.oldMove != null:
		replaceMoveDesc.currMove = shopMoveDesc.oldMove
		replaceMoveDesc.currMoveName = shopMoveDesc.oldMoveName
		replaceMoveDesc.updateUI(shopMoveDesc.oldMove, shopMoveDesc.oldMoveName)
		
		replaceMove.moveBeingReplaced = ""
		var critter = null
		
		if shopMoveDesc.oldMove[1] == "Fire":
			critter = partyNode.get_node("FireCritter")
		elif shopMoveDesc.oldMove[1] == "Grass":
			critter = partyNode.get_node("GrassCritter")
		elif shopMoveDesc.oldMove[1] == "Water":
			critter = partyNode.get_node("WaterCritter")
			
		confirmMove.critter = critter
			
		if critter != null:
			for i in 4:
				moveButtons[i].text = critter.moves[i]
		
		shopMoves.visible = false
		replaceMove.visible = true
