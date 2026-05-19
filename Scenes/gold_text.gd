extends Label

@onready var battleMenu = get_parent().get_parent().get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")

func updateUI():
	text = (str(partyNode.gold))
