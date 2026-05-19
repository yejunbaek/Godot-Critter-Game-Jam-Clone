extends Node2D

@onready var waveIntermissionUI = get_parent()
@onready var battleMenuUI = waveIntermissionUI.get_parent()

func showUI():
	var tween = create_tween()
	tween.tween_property(self, "position", Vector2(0, 0), 1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.play()

func hideUI():
	var tween = create_tween()
	tween.tween_property(self, "position", Vector2(0, 800), 1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.play()
