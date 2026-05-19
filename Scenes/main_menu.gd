extends Node2D

@onready var battleScene = get_parent()
@onready var partyNode = battleScene.get_node("Party")
@onready var enemyNode = battleScene.get_node("Enemies")
@onready var partyHPNode = battleScene.get_node("PartyHP")
@onready var enemyHPNode = battleScene.get_node("EnemyHP")
@onready var battleMenu = battleScene.get_node("BattleMenu")

func _ready() -> void:
	showMainMenu()
	
func showMainMenu():
	visible = true
	
	partyNode.visible = false
	enemyNode.visible = false
	partyHPNode.visible = false
	enemyHPNode.visible = false
	battleMenu.visible = false
