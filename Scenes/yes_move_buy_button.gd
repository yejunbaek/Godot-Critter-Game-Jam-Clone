extends Button

@export var cost = 50

@onready var confirmMove = get_parent()
@onready var moveUI = confirmMove.get_parent()
@onready var shopMoves = moveUI.get_node("ShopMoves")
@onready var shopUI = moveUI.get_parent()
@onready var goldText = shopUI.get_node("GoldText")
@onready var battleMenu = moveUI.get_parent().get_parent().get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")

func _on_pressed() -> void:
	if partyNode.gold >= cost:
		partyNode.gold -= cost
		
		if confirmMove.critter != null:
			print(confirmMove.critter.moves[confirmMove.moveNum-1])
			confirmMove.critter.moves[confirmMove.moveNum-1] = confirmMove.boughtMove
		
		shopMoves.visible = true
		confirmMove.visible = false
		
		goldText.updateUI()
