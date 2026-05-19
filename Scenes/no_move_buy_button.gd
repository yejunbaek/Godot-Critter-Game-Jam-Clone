extends Button

@onready var confirmMove = get_parent()
@onready var moveUI = confirmMove.get_parent()
@onready var replaceMove = moveUI.get_node("ReplaceMove")

func _on_pressed() -> void:
	replaceMove.visible = true
	confirmMove.visible = false
