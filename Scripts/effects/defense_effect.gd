extends Node2D


func update_def_effect(stage):
	var label: Label = $Label
	var shield_on: Sprite2D = $ShieldOn
	var shield_off: Sprite2D = $ShieldOff
	var shield_broken: Sprite2D = $ShieldBroken
	if stage > 0:
		shield_on.visible = true
		shield_off.visible = false
		shield_broken.visible = false
	elif stage < 0:
		stage *= -1
		shield_off.visible = false
		shield_on.visible = false
		shield_broken.visible = true
	else:
		shield_off.visible = true
		shield_on.visible = false
		shield_broken.visible = false
	label.text = str(stage)
