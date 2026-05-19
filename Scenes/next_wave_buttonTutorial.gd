extends Button

@onready var mainIntermissionUI = get_parent()
@onready var waveIntermissionUI = mainIntermissionUI.get_parent()
@onready var battleMenuUI = waveIntermissionUI.get_parent()
@onready var tutorial: Node2D = $"../../../.."

func _on_pressed() -> void:
	var battleScene = tutorial.get_parent()
	var mainMenu = battleScene.get_node("MainMenu")
	var partyNode = battleScene.get_node("Party")
	var enemyNode = battleScene.get_node("Enemies")
	var partyHPNode = battleScene.get_node("PartyHP")
	var enemyHPNode = battleScene.get_node("EnemyHP")
	var battleMenu = battleScene.get_node("BattleMenu")
	if waveIntermissionUI.canInput:
		waveIntermissionUI.canInput = false
		tutorial.queue_free()
		mainMenu.visible = true
	
		partyNode.visible = true
		enemyNode.visible = true
		partyHPNode.visible = true
		enemyHPNode.visible = true
		battleMenu.visible = true
			
		
