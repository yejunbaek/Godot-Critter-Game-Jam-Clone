extends TextureButton

@export var enemyNum = 0
var enemy = null

@onready var enemyCritterUI = get_parent()
@onready var battleMenu = enemyCritterUI.get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var enemyNode = battleScene.get_node("Enemies")
@onready var enemyPointer = enemyNode.get_node("Pointer")
@onready var partyCritterUI = battleMenu.get_node("PartyCritterUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")
@onready var tutorial: Node2D = $"../../.."


signal complete

func updateUI():
	if enemy != null and enemy.current_hp > 0:
		visible = true
	else:
		visible = false

func _on_pressed() -> void:
	if battleMenu.canInput:
		battleMenu.canInput = false
		battleMenu.attackedEnemyNode = enemy
		if tutorial.tutorial:
			emit_signal("complete")
		if tutorial.critter_moves:
			battleMenu.useMove()
			battleMenu.spawnActionCommand()
		
		enemyPointer.position = Vector2(100, -150 + (150 * (enemyNum - 1)))
		enemyPointer.visible = true
		
		var tween = create_tween().set_parallel()
		tween.tween_property(enemyCritterUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		prompt.visible = false
		prompt.text = "SELECT A CRITTER"
		tween.play()
		menuTimer.start(0.25)

func _on_mouse_entered() -> void:
	if battleMenu.canInput:
		enemyPointer.scale = Vector2(0.7, 0.7)
		enemyPointer.visible = true
		
		var tween = create_tween()
		tween.tween_property(enemyPointer, "position", Vector2(100, -150 + (150 * (enemyNum - 1))), 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(enemyPointer, "scale", Vector2(0.5, 0.5), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
