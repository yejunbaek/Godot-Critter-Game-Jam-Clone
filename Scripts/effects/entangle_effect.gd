extends Node2D



func update_entangle_effect(stage):
	var label: Label = $Label
	var Off: Sprite2D = get_node("Off")
	var On: Sprite2D = get_node("On")

	if stage != 0:
		Off.visible = false
		On.visible = true
	else:
		Off.visible = true
		On.visible = false
	label.text = str(stage)
