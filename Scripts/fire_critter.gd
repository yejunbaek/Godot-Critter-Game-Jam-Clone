extends TextureButton

@onready var partyCritterUI = get_parent()
@onready var battleMenu = partyCritterUI.get_parent()
@onready var actionUI = battleMenu.get_node("ActionUI")
@onready var menuTimer = battleMenu.get_node("Timer")

func _on_pressed() -> void:
	if battleMenu.fireTurn and battleMenu.canInput:
		battleMenu.canInput = false
		battleMenu.currCritter = "fire"
		
		var tween = create_tween().set_parallel()
		tween.tween_property(partyCritterUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(actionUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
		
		menuTimer.start(0.25)
