extends Button

@onready var mainMenu = get_parent()
@onready var battleScene = mainMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")
@onready var enemyNode = battleScene.get_node("Enemies")
@onready var partyHPNode = battleScene.get_node("PartyHP")
@onready var enemyHPNode = battleScene.get_node("EnemyHP")
@onready var battleMenu = battleScene.get_node("BattleMenu")

@onready var tutorialScene = preload("res://Scenes/tutorial.tscn")

func _on_pressed() -> void:
	mainMenu.visible = false
	
	partyNode.visible = false
	enemyNode.visible = false
	partyHPNode.visible = false
	enemyHPNode.visible = false
	battleMenu.visible = false
	
	var newTutorial = tutorialScene.instantiate()
	battleScene.add_child(newTutorial)
