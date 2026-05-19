extends Node2D

@onready var battleScene = get_parent()
@onready var bgm = battleScene.get_node("BGM")
@onready var waveText = get_node("WaveText")
@onready var timer = get_node("Timer")
var played = true

func _ready() -> void:
	timer.timeout.connect(hideUI)

func showUI():
	if battleScene.boss_round:
		waveText.text = "BOSS!!!"
	else:
		waveText.text = "WAVE " + str(battleScene.waveNum)
	
	modulate.a = 0
	scale = Vector2(2, 2)
	visible = true
	played = true
	
	var tween = create_tween().set_parallel()
	tween.tween_property(self, "scale", Vector2(1, 1), 1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)
	tween.tween_property(self, "modulate:a", 1, 0.5)
	tween.play()
	
	bgm.playMenu()
	
	timer.start(1.5)

func hideUI():
	if played:
		played = false
	
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 0, 1)
		tween.play()
		
		timer.start(1)
	else:
		visible = false
