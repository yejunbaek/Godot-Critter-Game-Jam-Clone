extends Button

@onready var mainIntermissionUI = get_parent()
@onready var waveIntermissionUI = mainIntermissionUI.get_parent()
@onready var shopUI = waveIntermissionUI.get_node("ShopUI")
@onready var timer = waveIntermissionUI.get_node("Timer")

func _on_pressed() -> void:
	if waveIntermissionUI.canInput:
		mainIntermissionUI.hideUI()
		shopUI.get_node("GoldText").updateUI()
		
		var tween = create_tween()
		tween.tween_property(shopUI, "position", Vector2(0, 0), 1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
		
		timer.start(1)
