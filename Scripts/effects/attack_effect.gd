extends Node2D


func update_atk_effect(stage):
	var label: Label = get_node("Label")
	var sword_off: Sprite2D = $SwordOff
	var sword_on: Sprite2D = $SwordOn
	var sword_broken: Sprite2D = get_node("SwordBroken")
	if stage > 0:
		sword_on.visible = true
		sword_off.visible = false
		sword_broken.visible = false

	elif stage < 0:
		stage *= -1
		sword_on.visible = false
		sword_off.visible = false
		sword_broken.visible = true
	else:
		sword_off.visible = true
		sword_broken.visible = false
		sword_on.visible = false
	label.text = str(stage)
