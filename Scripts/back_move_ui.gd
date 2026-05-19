extends Button

@onready var moveUI = get_parent()
@onready var battleMenu = moveUI.get_parent()
@onready var actionUI = battleMenu.get_node("ActionUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")

func _on_pressed() -> void:
	if battleMenu.canInput:
		battleMenu.canInput = false
		
		var tween = create_tween().set_parallel()
		tween.tween_property(moveUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(actionUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		prompt.text = "SELECT AN ACTION"
		tween.play()
		
		menuTimer.start(0.25)
