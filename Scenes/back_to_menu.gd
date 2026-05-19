extends Button

@onready var gameOverScreen = get_parent()
@onready var gameOverUI = gameOverScreen.get_parent()
@onready var battleScene = gameOverUI.get_parent()
@onready var mainMenu = battleScene.get_node("MainMenu")

func _on_pressed() -> void:
	if gameOverUI.canInput:
		gameOverUI.canInput = false
		
		gameOverUI.modulate.a = 0
		gameOverScreen.position = Vector2(0, 800)
		mainMenu.showMainMenu()
