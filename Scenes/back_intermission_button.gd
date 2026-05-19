extends Button

@onready var waveIntermissionUI = get_parent().get_parent()
@onready var mainIntermissionUI = waveIntermissionUI.get_node("MainMenu")
@onready var timer = waveIntermissionUI.get_node("Timer")

func _on_pressed() -> void:
	if waveIntermissionUI.canInput:
		waveIntermissionUI.canInput = false
		waveIntermissionUI.get_parent().inspectingWave = false
		
		var tween = create_tween().set_parallel()
		tween.tween_property(waveIntermissionUI.get_node("BG"), "modulate:a", 0.6, 1)
		tween.tween_property(get_parent(), "position", Vector2(0, 800), 1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
		
		mainIntermissionUI.showUI()
		
		timer.start(1)
