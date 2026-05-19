extends Button

@onready var mainMenu = get_parent()
@onready var battleScene = mainMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")
@onready var enemyNode = battleScene.get_node("Enemies")
@onready var partyHPNode = battleScene.get_node("PartyHP")
@onready var enemyHPNode = battleScene.get_node("EnemyHP")
@onready var battleMenu = battleScene.get_node("BattleMenu")


func _on_pressed() -> void:
	mainMenu.visible = false
	
	partyNode.visible = true
	enemyNode.visible = true
	partyHPNode.visible = true
	enemyHPNode.visible = true
	battleMenu.visible = true
	
	battleScene.startGame()
