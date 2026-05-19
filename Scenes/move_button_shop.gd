extends Button

@onready var shopUI = get_parent()
@onready var waveIntermissionUI = shopUI.get_parent()
@onready var armourUI = shopUI.get_node("ArmourUI")
@onready var itemUI = shopUI.get_node("ItemUI")
@onready var moveUI = shopUI.get_node("MoveUI")

func _on_pressed() -> void:
	if waveIntermissionUI.canInput:
		armourUI.visible = false
		itemUI.visible = false
		moveUI.visible = true
