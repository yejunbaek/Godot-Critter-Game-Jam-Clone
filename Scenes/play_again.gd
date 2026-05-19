extends Button

@onready var gameOverUI = get_parent().get_parent()
@onready var battleScene = gameOverUI.get_parent()

func _on_pressed() -> void:
	if gameOverUI.canInput:
		gameOverUI.canInput = false
		gameOverUI.hideUI()
		battleScene.startGame()
