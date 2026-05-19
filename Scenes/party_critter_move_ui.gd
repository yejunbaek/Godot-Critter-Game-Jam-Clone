extends Node2D

@onready var battleMenu = get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var critterPartyNode = battleScene.get_node("Party")

@onready var critterNodes = [
	critterPartyNode.get_node("FireCritter"),
	critterPartyNode.get_node("GrassCritter"),
	critterPartyNode.get_node("WaterCritter")
]

@onready var critterSelectButtons = [
	get_node("FireCritter"),
	get_node("GrassCritter"),
	get_node("WaterCritter")
]

func updateUI(revive):
	for i in 3:
		if critterNodes[i].hp > 0:
			critterSelectButtons[i].visible = not revive
		else:
			critterSelectButtons[i].visible = revive
