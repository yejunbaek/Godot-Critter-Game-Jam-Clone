extends Label

@onready var uiText = get_parent()
@onready var battleScene = uiText.get_parent()
@onready var battleMenu = battleScene.get_node("BattleMenu")
@onready var timer = get_node("Timer")

var canInput = false
var doneTyping = false
var lineIndex = 0
var charIndex = 0


signal done_typing

var textLines = []
var descForText = ""

func _ready() -> void:
	timer.timeout.connect(_on_timer_timeout)

# This listens for any user input corresponding to actions
func _process(delta):
	if canInput and (Input.is_action_just_pressed("action")):
		if not doneTyping:
			doneTyping = true
			text = descForText
			charIndex = descForText.length() + 1
		else:
			lineIndex += 1
			printLine()

func typeText(textDesc):
	textLines = textDesc
	lineIndex = 0
	charIndex = 0
				
	var tween = create_tween()
	tween.tween_property(uiText, "position", Vector2(0, 225), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.play()
		
	printLine()
	
func printLine():
	if lineIndex < textLines.size():
		canInput = true
		doneTyping = false
		charIndex = 0
		descForText = textLines[lineIndex]
		text = ""
				
		timer.start()
	else:
		emit_signal("done_typing")
		canInput = false
		
		var tween = create_tween()
		tween.tween_property(uiText, "position", Vector2(0, 600), 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()

func _on_timer_timeout():
	charIndex += 1
	
	if charIndex <= descForText.length():
		text = descForText.left(charIndex)
		timer.start()
	else:
		doneTyping = true
