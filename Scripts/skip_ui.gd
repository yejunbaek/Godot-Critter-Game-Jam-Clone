extends Button

@onready var actionUI = get_parent()
@onready var battleMenu = actionUI.get_parent()
@onready var partyCritterUI = battleMenu.get_node("PartyCritterUI")
@onready var menuTimer = battleMenu.get_node("Timer")

func _on_pressed() -> void:
	if battleMenu.canInput:
		battleMenu.canInput = false
		battleMenu.currCritter = ""
		
		var tween = create_tween().set_parallel()
		tween.tween_property(actionUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(partyCritterUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
		
		menuTimer.start(0.25)
