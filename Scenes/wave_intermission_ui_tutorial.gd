extends Node2D

@onready var battleMenu = get_parent()
@onready var timer = get_node("Timer")

var canInput = false

func _ready() -> void:
	timer.timeout.connect(activateInput)

func startIntermission():
	canInput = true
	battleMenu.inIntermission = true
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1, 1)
	tween.play()
	
	get_node("MainMenu").showUI()

func activateInput():
	canInput = true
