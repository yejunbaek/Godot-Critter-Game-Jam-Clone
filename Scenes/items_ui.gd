extends Button

@onready var actionUI = get_parent()
@onready var battleMenu = actionUI.get_parent()
@onready var itemUI = battleMenu.get_node("ItemUI")
@onready var partyCritterMoveUI = battleMenu.get_node("PartyCritterMoveUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")

func _on_pressed() -> void:
	if battleMenu.canInput:
		battleMenu.canInput = false
		battleMenu.currItem = 0
		itemUI.updateUI()
		
		var tween = create_tween().set_parallel()
		tween.tween_property(actionUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(itemUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		prompt.text = "SELECT AN ITEM"
		tween.play()
		
		menuTimer.start(0.25)
