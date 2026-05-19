extends Button

@onready var mainIntermissionUI = get_parent()
@onready var waveIntermissionUI = mainIntermissionUI.get_parent()
@onready var itemUI = waveIntermissionUI.get_node("ItemUI")
@onready var timer = waveIntermissionUI.get_node("Timer")

func _on_pressed() -> void:
	if waveIntermissionUI.canInput:
		mainIntermissionUI.hideUI()
		itemUI.get_node("Select").updateUI()
		itemUI.get_node("Use").updateUI()
		
		var tween = create_tween()
		tween.tween_property(itemUI, "position", Vector2(0, 0), 1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
		
		timer.start(1)
