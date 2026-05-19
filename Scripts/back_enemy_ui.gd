extends Button

@onready var enemyCritterUI = get_parent()
@onready var battleMenu = enemyCritterUI.get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var enemyNode = battleScene.get_node("Enemies")
@onready var enemyPointer = enemyNode.get_node("Pointer")
@onready var moveUI = battleMenu.get_node("MoveUI")
@onready var itemUI = battleMenu.get_node("ItemUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")

var backType = 1

func _on_pressed() -> void:
	if battleMenu.canInput:
		battleMenu.canInput = false
		
		var tween = create_tween().set_parallel()
		tween.tween_property(enemyCritterUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		
		print("back type: " + str(backType))
		
		if backType == 1:
			tween.tween_property(moveUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			prompt.text = "SELECT A MOVE"
		else:
			tween.tween_property(itemUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			prompt.text = "SELECT AN ITEM"
		
		tween.play()
		
		enemyPointer.visible = false
		
		menuTimer.start(0.25)


func _on_moves_pressed() -> void:
	if not enemyCritterUI == battleMenu.get_node("EnemyCritterUI"):
		backType = 1


func _on_items_pressed() -> void:
	if not enemyCritterUI == battleMenu.get_node("EnemyCritterUI"):
		backType = 2
