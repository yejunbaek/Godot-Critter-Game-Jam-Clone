extends Button

@onready var useUI = get_parent()
@onready var itemUI = useUI.get_parent()
@onready var selectUI = itemUI.get_node("Select")

func _on_pressed() -> void:
	selectUI.updateUI()
	selectUI.visible = true
	useUI.visible = false
