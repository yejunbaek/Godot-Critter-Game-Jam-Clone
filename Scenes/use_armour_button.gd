extends TextureButton

@onready var selectNode = get_parent().get_parent().get_parent()
@onready var itemUI = selectNode.get_parent()
@onready var useNode = itemUI.get_node("Use")
@onready var battleMenu = itemUI.get_parent().get_parent()

func _on_pressed() -> void:
	selectNode.visible = false
	
	if get_parent().get_parent().name == "Armours":
		useNode.showUI(get_parent().name, get_parent().get_parent().name, true, true, true)
	else:
		if get_parent().name == "XP":
			useNode.showUI(get_parent().name, get_parent().get_parent().name, true, true, true)
		elif get_parent().name == "Heal":
			useNode.showUI(get_parent().name, get_parent().get_parent().name, battleMenu.fireUp, battleMenu.grassUp, battleMenu.waterUp)
		elif get_parent().name == "Revive":
			useNode.showUI(get_parent().name, get_parent().get_parent().name, not battleMenu.fireUp, not battleMenu.grassUp, not battleMenu.waterUp)
