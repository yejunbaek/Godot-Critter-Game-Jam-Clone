extends TextureButton

@onready var partyCritterUI = get_parent()
@onready var battleMenu = partyCritterUI.get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")
@onready var partyPointer = partyNode.get_node("Pointer")
@onready var moveUI = battleMenu.get_node("MoveUI")
@onready var actionUI = battleMenu.get_node("ActionUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")

@onready var critter = partyNode.get_node("FireCritter")
signal complete
func _on_pressed() -> void:
	
	print("battleMenu.canInput is " + str(battleMenu.canInput))
	if battleMenu.fireTurn and battleMenu.canInput:
		battleMenu.canInput = false
		battleMenu.currCritter = "fire"
		battleMenu.critterNode = critter
		
		moveUI.updateMoveUI(critter)
		
		var tween = create_tween().set_parallel()
		tween.tween_property(partyCritterUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(actionUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		prompt.text = "SELECT AN ACTION"
		tween.play()
		menuTimer.start(0.25)
		emit_signal("complete")

func _on_mouse_entered() -> void:
	if battleMenu.canInput:
		partyPointer.scale = Vector2(0.7, 0.7)
		partyPointer.visible = true
		
		var tween = create_tween()
		tween.tween_property(partyPointer, "position", Vector2(-100, -150), 0.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(partyPointer, "scale", Vector2(0.5, 0.5), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
