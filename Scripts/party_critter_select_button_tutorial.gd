extends TextureButton

@export var enemyNum = 0
var critter = null

@onready var enemyCritterUI = get_parent()
@onready var battleMenu = enemyCritterUI.get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var enemyNode = battleScene.get_node("Enemies")
@onready var enemyPointer = enemyNode.get_node("Pointer")
@onready var partyCritterUI = battleMenu.get_node("PartyCritterUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")
@onready var tutorial: Node2D = $"../../.."


func updateUI():
	if critter != null and critter.hp > 0:
		visible = true
	else:
		visible = false

func _on_pressed() -> void:
	if battleMenu.canInput:
		battleMenu.canInput = false
		battleMenu.attackedEnemyNode = critter
		
		enemyPointer.position = Vector2(-300, -150 + (150 * (enemyNum - 1)))
		enemyPointer.visible = true
		
		battleMenu.useMove()
		battleMenu.spawnActionCommand()

func _on_mouse_entered() -> void:
	if battleMenu.canInput:
		enemyPointer.scale = Vector2(0.7, 0.7)
		enemyPointer.visible = true
		
		var tween = create_tween()
		tween.tween_property(enemyPointer, "position", Vector2(-300, -150 + (150 * (enemyNum - 1))), 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(enemyPointer, "scale", Vector2(0.5, 0.5), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
