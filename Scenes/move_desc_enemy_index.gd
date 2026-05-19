extends Node2D

@onready var moveNameText = get_node("MoveNameText")
@onready var moveDescText = get_node("MoveDescText")
@onready var movePowerText = get_node("PowerText")

@onready var moveUI = get_parent()
@onready var battleMenu = moveUI.get_parent()

var oldMove = null

@onready var enemies = {
	"Dullfin": [["Life Wave", "Crunch", "", ""], "Ocean Gift", preload("res://Enemy/Dullfin.tscn")],
	"Fleethorn": [["Nature Blade", "", "", ""], "Vital Bloom", preload("res://Enemy/Fleethorn.tscn")],
	"Ignarak": [["Fire Tail", "Bite", "", ""], "Flame Boost", preload("res://Enemy/Ignarak.tscn")],
	"Mystiwisp": [["Verdant Blessing", "", "", ""], "No Passive", preload("res://Enemy/Mystiwisp.tscn")],
	"Nullvyrn": [["Midnight Meteor", "Moonlit Strike", "Lunar Grace", "Metamorphosis"], "No Passive", preload("res://Enemy/Nullvyrn.tscn")],
	"Scarfin": [["Aqua Fang", "", "", ""], "Ocean Predator", preload("res://Enemy/Scarfin.tscn")],
	"Serenox": [["Crunch", "Kindle Kiss", "", ""], "No Passive", preload("res://Enemy/Serenox.tscn")],
	"Thornusk": [["Scratch", "", "", ""], "Nature Shield", preload("res://Enemy/Thornusk.tscn")],
	"Torrentide": [["Scale Bash", "Steam Spout", "", ""], "No Passive", preload("res://Enemy/Torrentide.tscn")],
	"Volcarden": [["Ash Fang", "Ember Crust", "", ""], "No Passive", preload("res://Enemy/Volcarden.tscn")]
}

var moves = {
	"Crunch": [10, "Normal", "Deals small normal damage"],
	"Bite": [10, "Normal", "Deals small normal damage"],
	"Scratch": [10, "Normal", "Deals small normal damage"],
	"Midnight Meteor": [50, "Normal", "Deals big normal damage on targetted critter and normal damage on other critters"],
	"Moonlit Strike": [60, "Normal", "Deals big damage. Move's change according to critter type and can inflict status effect."],
	"Lunar Grace": [0, "Normal", "Heals based on missing health and has a chance to cleanses the critter"],
	"Metamorphosis": [0, "Normal", "Changes element type of critter and transforms Moonlit Strike"],
	
	"Fire Tail": [30, "Fire", "Deals fire damage and has a chance to burn and activate Flame Boost"],
	"Ash Fang": [20, "Fire", "Deals fire damage and has a small chance to burn and decrease defense"],
	"Kindle Kiss": [0, "Fire", "Heals critters every wave"],
	"Ember Crust": [0, "Fire", "Increases defense, crit rate and crit damage for all enemies"],
	
	"Nature Blade": [20, "Grass", "Deals grass damage. Loses hp if hp is over 50% and gains hp if hp is under 50%"],
	"Verdant Blessing": [20, "Grass", "Supports enemies depending on mode. Cycles through healing, defense up, attack up, and defense down."],
	
	"Life Wave": [20, "Water", "Deals water damage and heals enemies according to damage dealt"],
	"Aqua Fang": [20, "Water", "Deals water damage and has a chance to soak"],
	"Scale Bash": [20, "Water", "Deals water damage and has a chance to steal defense and soak"],
	"Steam Spout": [20, "Water", "Deals water damage to all critters and has a chance to steal defense from targetted critter"]
}

var passives = {
	"Ocean Gift": "Heals and increase max hp of all enemies when defeated",
	"Vital Bloom": "Deals double damage when hp is under 20%",
	"Flame Boost": "Increases attack stage when triggered",
	"Ocean Predator": "Targets a single critter and gains crit rate and crit damage",
	"Nature Shield": "Increases defense when hit and has a chance to inflict entangled",
	"No Passive": "This critter has no passive!"
}

func updateUI(moveName):
	if moveName == null:
		moveNameText.text = ""
		moveDescText.text = ""
		movePowerText.text = ""
		
	else:
		moveNameText.text = moveName
		moveDescText.text = moves[moveName][2]
		movePowerText.text = "Power: " + str(moves[moveName][0])
		
		if moveName == "Verdant Blessing":
			moveDescText.set("theme_override_font_sizes/font_size", 16)
		elif moveName == "Steam Spout":
			moveDescText.set("theme_override_font_sizes/font_size", 18)
		else:
			moveDescText.set("theme_override_font_sizes/font_size", 20)
		
		if moveName != oldMove:
			oldMove = moveName
			scale = Vector2(0.8, 0.8)
			
			var tween = create_tween()
			tween.tween_property(self, "scale", Vector2(0.7, 0.7), 0.1).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.play()
