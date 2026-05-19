extends Node2D

@onready var battleMenu = get_parent().get_parent().get_parent()

func updateUI():
	get_node("Armours/Attack/Button/Count").text = str(battleMenu.items["Attack"])
	get_node("Armours/Defense/Button/Count").text = str(battleMenu.items["Defense"])
	get_node("Armours/HP/Button/Count").text = str(battleMenu.items["HP"])
	
	get_node("Items/XP/Button/Count").text = str(battleMenu.items["XP"])
	get_node("Items/Heal/Button/Count").text = str(battleMenu.items["Heal"])
	get_node("Items/Revive/Button/Count").text = str(battleMenu.items["Revive"])
