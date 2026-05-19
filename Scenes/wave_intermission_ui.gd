extends Node2D

@onready var battleMenu = get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var bgm = battleScene.get_node("BGM")
@onready var timer = get_node("Timer")

var canInput = false

func _ready() -> void:
	timer.timeout.connect(activateInput)

func startIntermission():
	canInput = true
	battleMenu.inIntermission = true
	
	get_node("MainMenu").showUI()
	get_node("ShopUI/MoveUI").rerollMoves()
	get_node("ShopUI/MoveUI/ShopMoves/Reroll").cost = 10
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1, 1)
	tween.play()
	
	bgm.playVictory()

func activateInput():
	canInput = true
