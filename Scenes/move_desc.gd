extends Node2D

@onready var moveNameText = get_node("MoveNameText")
@onready var moveDescText = get_node("MoveDescText")
@onready var movePowerText = get_node("PowerText")

@onready var moveUI = get_parent()
@onready var battleMenu = moveUI.get_parent()

var oldMove = null

var enemies = {
	"Dullfin": [["Life Wave", "Crunch", "", ""], "Ocean's Gift"],
	"Fleethorn": [["Nature’s Blade", "", "", ""], "Vital Bloom"],
	"Ignarak": [["Fire Tail", "Bite", "", ""], "Flame Boost"],
	"Mystiwisp": [["Verdant's Blessing", "", "", ""], ""],
	"Nullvyrn": [["Midnight Meteor", "Elemental Burst", "Lunar Grace", "Metamorphosis"], ""],
	"Scarfin": [["Aqua Fang", "", "", ""], "Ocean's Predator"],
	"Serenox": [["Crunch", "Kindle Kiss", "", ""], ""],
	"Thornask": [["Scratch", "", "", ""], "Nature’s Shield"],
	"Torrentide": [["Scale Bash", "Steam Spout", "", ""], ""],
	"Volcarden": [["Ash Fang", "Ember Crust", "", ""], ""]
}

var moves = {
	"Crunch": [10, "Normal", "Deals small normal damage"],
	"Bite": [10, "Normal", "Deals small normal damage"],
	"Scratch": [10, "Normal", "Deals small normal damage"],
	"Midnight Meteor": [50, "Normal", "Deals big normal damage on targetted critter and normal damage on other critters"],
	"Elemental Burst": [60, "Normal", "Deals big damage. Move type is the same as critter type."],
	"Lunar Grace": [0, "Normal", "Heals based on missing health"],
	"Metamorphosis": [0, "Normal", "Changes element type of critter"],
	
	"Fire Tail": [30, "Fire", "Deals fire damage and has a chance to burn and activate Flame Boost"],
	"Ash Fang": [20, "Fire", "Deals fire damage and has a small chance to burn and decrease defense"],
	"Kindle Kiss": [0, "Fire", "Deals fire damage and has a small chance to burn and decrease defense"],
	"Ember Crust": [0, "Fire", "Increases defense, crit rate and crit damage for all enemies"],
	
	"Nature's Blade": [20, "Grass", "Deals grass damage. Loses hp if hp is over 50% and gains hp if hp is under 50%"],
	"Verdant's Blessing": [20, "Grass", "Supports enemies depending on mode. Cycles through healing, defense up, attack up, and defense down."],
	
	"Life Wave": [20, "Water", "Deals water damage and heals enemies according to damage dealt"],
	"Aqua Fang": [20, "Water", "Deals water damage"],
	"Scale Bash": [20, "Water", "Deals water damage and has a chance to steal defense"],
	"Steam Spout": [20, "Water", "Deals water damage to all critters and has a chance to steal defense from targetted critter"]
}

var passives = {
	"Ocean's Gift": "Heals and increase max hp of all enemies when defeated",
	"Vital Bloom": "Deals double damage when hp is under 20%",
	"Flame Boost": "Increases attack stage when triggered",
	"Ocean's Predator": "Targets a single critter and gains crit rate and crit damage",
	"Nature's Shield": "Increases defense when hit",
	"": "This critter has no passive!"
}

func updateUI(moveInfo, moveName):
	if moveInfo == null:
		moveNameText.text = ""
		moveDescText.text = ""
		movePowerText.text = ""
		
	else:
		moveNameText.text = moveName
		moveDescText.text = moveInfo[4]
		
		var power = 0
		
		for effect in moveInfo[0]:
			if effect[0] == "damage":
				power = effect[1] * 10
		
		movePowerText.text = "Power: " + str(power)
		
		if moveInfo != oldMove:
			oldMove = moveInfo
			scale = Vector2(1.1, 1.1)
			
			var tween = create_tween()
			tween.tween_property(self, "scale", Vector2(1, 1), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.play()
