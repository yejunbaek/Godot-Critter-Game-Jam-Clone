extends Button

@export var cost = 10

@onready var shopUI = get_parent().get_parent().get_parent()
@onready var goldText = shopUI.get_node("GoldText")
@onready var waveIntermissionUI = shopUI.get_parent()
@onready var battleMenu = waveIntermissionUI.get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")

func updateUI():
	text = "REROLL COST: " + str(cost)

func _on_pressed() -> void:
	if partyNode.gold >= cost:
		partyNode.gold -= cost
		cost += 5
		goldText.updateUI()
		get_parent().get_parent().rerollMoves()
		updateUI()

func _on_shop_pressed() -> void:
	updateUI()
