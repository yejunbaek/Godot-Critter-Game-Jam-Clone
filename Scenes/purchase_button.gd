extends Button

@onready var itemType = get_parent().name
@export var cost = 100

@onready var quantityText = get_parent().get_node("QuantityText")
@onready var shopUI = get_parent().get_parent().get_parent()
@onready var goldText = shopUI.get_node("GoldText")
@onready var waveIntermissionUI = shopUI.get_parent()
@onready var battleMenu = waveIntermissionUI.get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")

func updateUI():
	quantityText.text = "You have: " + str(battleMenu.items[itemType])

func _on_pressed() -> void:
	if partyNode.gold >= cost:
		partyNode.gold -= cost
		goldText.updateUI()
		battleMenu.addItem(itemType)
		updateUI()

func _on_shop_pressed() -> void:
	print("asdf")
	updateUI()
