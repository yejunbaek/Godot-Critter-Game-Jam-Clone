extends Button

@onready var mainIntermissionUI = get_parent()
@onready var waveIntermissionUI = mainIntermissionUI.get_parent()
@onready var battleMenuUI = waveIntermissionUI.get_parent()
@onready var inspectUI = waveIntermissionUI.get_node("InspectUI")
@onready var timer = waveIntermissionUI.get_node("Timer")

func _on_pressed() -> void:
	if waveIntermissionUI.canInput:
		waveIntermissionUI.canInput = false
		waveIntermissionUI.get_parent().inspectingWave = true
		mainIntermissionUI.hideUI()
		
		var tween = create_tween().set_parallel()
		tween.tween_property(waveIntermissionUI.get_node("BG"), "modulate:a", 0, 1)
		tween.tween_property(inspectUI, "position", Vector2(0, 0), 1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
		
		timer.start(1)
