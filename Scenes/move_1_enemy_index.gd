extends Button

@onready var movesUI = get_parent()
@onready var enemyInfoUI = movesUI.get_parent()
@onready var moveDesc = enemyInfoUI.get_node("MoveDesc")

func _on_mouse_entered() -> void:
	moveDesc.updateUI(text)
