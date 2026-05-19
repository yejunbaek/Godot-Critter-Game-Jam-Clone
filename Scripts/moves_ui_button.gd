extends Button

@onready var actionUI = get_parent()
@onready var battleMenu = actionUI.get_parent()
@onready var moveUI = battleMenu.get_node("MoveUI")
@onready var partyCritterMoveUI = battleMenu.get_node("PartyCritterMoveUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")
signal complete

func _on_pressed() -> void:
	if battleMenu.canInput:
		battleMenu.canInput = false
		battleMenu.currItem = 0
		
		moveUI.get_node("MoveDesc").updateUI(null, null)
		
		var tween = create_tween().set_parallel()
		tween.tween_property(actionUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(moveUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		prompt.text = "SELECT A MOVE"
		tween.play()
		emit_signal("complete")
		menuTimer.start(0.25)
