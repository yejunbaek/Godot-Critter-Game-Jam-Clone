extends Button

@export var moveNum = 0

@onready var replaceMove = get_parent()
@onready var moveUI = replaceMove.get_parent()
@onready var confirmMove = moveUI.get_node("ConfirmMove")
@onready var moveDesc = replaceMove.get_node("MoveDesc")
@onready var battleMenu = get_parent().get_parent().get_parent().get_parent().get_parent()

func _on_mouse_entered() -> void:
	if not text == "":
		moveDesc.updateUI(battleMenu.moves[text], text)
	else:
		moveDesc.updateUI("", text)

func _on_mouse_exited() -> void:
	moveDesc.updateUI(moveDesc.currMove, moveDesc.currMoveName)

func _on_pressed() -> void:
	if not text == "":
		confirmMove.get_node("ReplacedMoveDesc").updateUI(battleMenu.moves[text], text)
	else:
		confirmMove.get_node("ReplacedMoveDesc").updateUI("", text)
		
	confirmMove.get_node("BoughtMoveDesc").updateUI(moveDesc.currMove, moveDesc.currMoveName)
	confirmMove.boughtMove = moveDesc.currMoveName
	confirmMove.moveNum = moveNum
	
	confirmMove.visible = true
	replaceMove.visible = false
