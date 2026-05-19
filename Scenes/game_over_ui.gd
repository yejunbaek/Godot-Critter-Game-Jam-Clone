extends Node2D

@onready var gameOverScreen = get_node("GameOverScreen")
@onready var battleScene = get_parent()

var canInput = true

func showUI():
	canInput = true
	battleScene.get_node("BattleMenu").inGameOver = true
	
	gameOverScreen.get_node("WaveText").text = "You made it to Wave " + str(battleScene.waveNum) + "!"
	
	var tween = create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 1, 2)
	tween.tween_property(gameOverScreen, "position", Vector2(0, 0), 2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.play()

func hideUI():
	print("asdf")
	canInput = false
	
	var tween = create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 0, 2)
	tween.tween_property(gameOverScreen, "position", Vector2(0, 800), 2).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.play()
