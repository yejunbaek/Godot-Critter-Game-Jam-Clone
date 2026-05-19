extends Node2D

@onready var menu = get_node("Menu")
@onready var victory = get_node("Victory")

var lastPos = 0.0

func _ready() -> void:
	menu.play()

func playMenu():
	victory.stop()
	
	if menu.stream_paused:
		menu.play(lastPos)

func playVictory():
	menu.stream_paused = true
	lastPos = menu.get_playback_position()
	victory.play()
