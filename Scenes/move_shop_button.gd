extends Button

@onready var shopMovesUI = get_parent()
@onready var moveDesc = shopMovesUI.get_node("MoveDesc")
@onready var battleMenu = get_parent(). get_parent().get_parent().get_parent().get_parent()

func _on_pressed() -> void:
	moveDesc.updateUI(battleMenu.moves[text], text)
