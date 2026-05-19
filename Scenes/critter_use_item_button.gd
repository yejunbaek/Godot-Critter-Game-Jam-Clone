extends TextureButton

@onready var critterType = get_parent()
@onready var useUI = critterType.get_parent()

func _on_pressed() -> void:
	useUI.useItem(critterType.name)
