extends Button

@onready var replaceMove = get_parent()
@onready var moveUI = replaceMove.get_parent()
@onready var shopMoves = moveUI.get_node("ShopMoves")

func _on_pressed() -> void:
	shopMoves.visible = true
	replaceMove.visible = false
