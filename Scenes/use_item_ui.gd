extends Node2D

@onready var battleMenu = get_parent().get_parent().get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var partyNode = battleScene.get_node("Party")

@onready var partyCritters = [
	partyNode.get_node("FireCritter"),
	partyNode.get_node("GrassCritter"),
	partyNode.get_node("WaterCritter")
]

@onready var critterButtons = [
	get_node("FireCritter"),
	get_node("GrassCritter"),
	get_node("WaterCritter")
]

@onready var armourSprites = [
	preload("res://Sprites/ATTACK ARMOUR.png"),
	preload("res://Sprites/DEFENSE ARMOUR.png"),
	preload("res://Sprites/HP ARMOUR.png")
]

var currItemCat = ""
var currItemType = ""

func showUI(itemType, itemCat, showFire, showGrass, showWater):
	currItemCat = itemCat
	currItemType = itemType
	
	updateUI()
	
	get_node("FireCritter").visible = showFire
	get_node("GrassCritter").visible = showGrass
	get_node("WaterCritter").visible = showWater
	
	visible = true

func updateUI():
	if currItemType != "":
		if currItemCat == "Armours":
			get_node("Title").text = "WHO WILL EQUIP THE " + currItemType.to_upper() + " ARMOUR?"
		else:
			get_node("Title").text = "WHO WILL USE THE " + currItemType.to_upper() + "?"
		
		get_node("Quantity").text = "You have: " + str(battleMenu.items[currItemType])
		
		get_node("FireCritter/FireHP").updateHP()
		get_node("GrassCritter/GrassHP").updateHP()
		get_node("WaterCritter/WaterHP").updateHP()
		
		for i in 3:
			if partyCritters[i].currArmour == 0:
				critterButtons[i].get_node("Armour").visible = false
			else:
				critterButtons[i].get_node("Armour").texture = armourSprites[partyCritters[i].currArmour - 1]
				critterButtons[i].get_node("Armour").visible = true

func useItem(critterType):
	if battleMenu.items[currItemType] > 0:
		if critterType == "FireCritter":
			battleMenu.attackedEnemyNode = partyNode.get_node("FireCritter")
			
		elif critterType == "GrassCritter":
			battleMenu.attackedEnemyNode = partyNode.get_node("GrassCritter")
			
		elif critterType == "WaterCritter":
			battleMenu.attackedEnemyNode = partyNode.get_node("WaterCritter")
		
		if currItemType == "Attack":
			battleMenu.currItem = 1
		elif currItemType == "Defense":
			battleMenu.currItem = 2
		elif currItemType == "HP":
			battleMenu.currItem = 3
		elif currItemType == "XP":
			battleMenu.currItem = 4
		elif currItemType == "Heal":
			battleMenu.currItem = 5
		elif currItemType == "Revive":
			battleMenu.currItem = 6
			
		battleMenu.spawnActionCommand()
		updateUI()
