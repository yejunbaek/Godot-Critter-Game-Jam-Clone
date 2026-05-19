extends Button

@onready var moveUI = get_parent()
@onready var battleMenu = moveUI.get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")
@onready var partyPointer = partyNode.get_node("Pointer")
@onready var partyCritterUI = battleMenu.get_node("PartyCritterUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")

func _on_pressed() -> void:
	if battleMenu.canInput:
		battleMenu.canInput = false
		battleMenu.currItem = 0
		
		var tween = create_tween().set_parallel()
		tween.tween_property(moveUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(partyCritterUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		prompt.text = "SELECT A CRITTER"
		tween.play()
		
		partyPointer.visible = false
		menuTimer.start(0.25)
