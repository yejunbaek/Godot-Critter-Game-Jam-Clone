extends TextureButton

@onready var hpBar = get_parent()
@onready var battleScene
@onready var battleMenu
@onready var enemyInfoUI

func _ready() -> void:
	if not hpBar.isInfoBar:
		battleScene = hpBar.get_parent().get_parent()
		battleMenu = battleScene.get_node("BattleMenu")
		print(battleMenu)
		enemyInfoUI = battleMenu.get_node("EnemyInfoUI")

func _on_pressed() -> void:
	if battleMenu.canInput and not (battleMenu.inIntermission and not battleMenu.inspectingWave) and not battleMenu.inGameOver:
		enemyInfoUI.updateUI(hpBar.enemy)
