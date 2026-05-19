extends Node2D

@export var critterName = ""
@export var critterType = ""
@export var level = 1
@export var exp = 0
@export var base_scaling = 10
@export var max_exp = 0

@export var base_hp = 10
@export var hp = 10
@export var maxHP = 10

@export var base_attack = 1
@export var attack = 1

@export var base_defense =1
@export var defense = 1
@export var defenseReduction = 1
@export var speed = 1
@export var is_targeted = false
@export var burned_turns = 0
@export var moves = [
	"Hit",
	"",
	"",
	""
]
@export var effects = {
	"Entangled":0,
	"Burned":0,
	"Soaked":0
}

@onready var partyNode
@onready var battleScene
@onready var enemiesNode
@onready var battleMenu
@onready var partyHP
var hpBar

@export var isUICritter = false


@export var attack_stage = 0
@export var attack_stage_rounds = 0
@export var defense_stage_rounds = 0
@export var defense_stage = 0
@export var current_attack = 0
@export var current_defense = 0

@export var status_multiplier = 0

@onready var hit: AnimatedSprite2D = $Hit
@onready var atkup: AnimatedSprite2D = $atkup
@onready var defup: AnimatedSprite2D = $defup
@onready var defdown: AnimatedSprite2D = $defdown
@onready var heal: AnimatedSprite2D = $heal
@onready var atkdown: AnimatedSprite2D = $atkdown



@export var healing_stage = 0

var currArmour = 0


func _ready() -> void:
	if not isUICritter:
		partyNode = get_parent()
		battleScene = partyNode.get_parent()
		enemiesNode = battleScene.get_node("Enemies")
		battleMenu = battleScene.get_node("BattleMenu")
		partyHP = battleScene.get_node("PartyHP")
		
		if critterType == "Fire":
			critterName = "Pyrix"
			hpBar = partyHP.get_node("FireHP")

			moves = [
				"Crunch",
				"",
				"",
				""
			]
			effects = {
				"Entangled":0,
				"Burned":0,
				"Soaked":0
			}
		if critterType == "Grass":
			critterName = "Spriggle"
			hpBar = partyHP.get_node("GrassHP")

			
			moves = [
				"Scratch",
				"",
				"",
				""
			]
			effects = {
				"Entangled":0,
				"Burned":0,
				"Soaked":0
			}
		if critterType == "Water":
			hpBar = partyHP.get_node("WaterHP")
			critterName = "Coralyn"
			
			moves = [
				"Bite",
				"",
				"",
				""
			]
			effects = {
				"Entangled":0,
				"Burned":0,
				"Soaked":0
			}
		level = 1

		hp = ((2*base_hp)/100*level)+level+10
		maxHP = ((2*base_hp)/100*level)+level+10
		
		defense = floor(floor((4*base_defense*level)/100)*2+5)
		current_defense = defense
		
		attack = floor( floor( ( (2 * base_attack) * level ) / 100 ) + 5 )
		current_attack = attack
		print(attack, " attack ", name)
		print(defense, " defense ", name)	
		print(hp, " hp ", name)
		hpBar.critter = self
		hpBar.update_effects()
		hpBar.updateHP()


func is_red():
	if hp > maxHP*0.30:
		return false
	return true
	
func is_orange():
	if hp > maxHP*0.50:
		return false 
	return true




func activateEffects():
	partyNode = get_parent()
	battleScene = partyNode.get_parent()
	partyHP = battleScene.get_node("PartyHP")
	var uiDescText = battleMenu.uiDescText
	
	for status in effects:
		if effects[status] > 0:
			if status == "Burned":
				if is_in_group("Grass"):
					#add text
					
					hpBar = partyHP.get_node("GrassHP")
					atk_stage_decrease()
					effects[status] -= 1
					#1/16 dmg
					var dmg = roundi(maxHP/16.0)
					if dmg == 0:
						dmg = 1
					changeHP(-dmg)
					hpBar.updateHP()
					uiDescText.append(critterName + " took " + str(dmg) + " damage from being burned")
					uiDescText.append(critterName + "'s attack is decreased")
				elif is_in_group("Fire"):
					hpBar = partyHP.get_node("FireHP")
					atk_stage_increase()
					effects[status] -= 1
					#heal 1/16
					var heal = roundi(maxHP/16.0)
					if heal == 0:
						heal = 1
					if hp + heal >= maxHP:
						heal = maxHP - hp
					changeHP(heal)
					hpBar.updateHP()
					uiDescText.append(critterName + "'s healed for " + str(heal) + " health from being burned")
					uiDescText.append(critterName + "'s attack is increased")
				else:
					uiDescText.append(critterName + " is unaffected from being burned")
					status_multiplier = 1
					effects[status] -= 1
			elif status == "Soaked":
				if is_in_group("Fire"):
					hpBar = partyHP.get_node("FireHP")
					hpBar.critter = self
					atk_stage_decrease()
					effects[status] -= 1
					#1/16 dmg
					var dmg = roundi(maxHP/16.0)
					if dmg == 0:
						dmg = 1
					changeHP(-dmg)
					hpBar.updateHP()
					uiDescText.append(critterName + " took " + str(dmg) + " damage from being soaked")
					uiDescText.append(critterName + "'s attack is decreased")
					
				elif is_in_group("Water"):
					hpBar = partyHP.get_node("WaterHP")
					hpBar.critter = self
					atk_stage_increase()
					effects[status] -= 1
					#heal 1/16
					var heal = roundi(maxHP/16.0)
					if heal == 0:
						heal = 1
					if hp + heal >= maxHP:
						heal = maxHP - hp
					changeHP(heal)
					hpBar.updateHP()
					uiDescText.append(critterName + "'s healed for " + str(heal) + " health from being soaked")
					uiDescText.append(critterName + "'s attack is increased")
				else:
					uiDescText.append(critterName + " is unaffected from being soaked")
					status_multiplier = 1
					effects[status] -= 1
			elif status == "Entangled":
				if is_in_group("Water"):
					hpBar = partyHP.get_node("WaterHP")
					hpBar.critter = self
					atk_stage_decrease()
					effects[status] -= 1
					#1/16 dmg
					var dmg = roundi(maxHP/16.0)
					print(dmg, " dmg")
					if dmg == 0:
						dmg = 1
					hpBar.critter = self
					changeHP(-dmg)
					hpBar.updateHP()
					uiDescText.append(critterName + " took " + str(dmg) + " damage from being entangled")
					uiDescText.append(critterName + "'s attack is decreased")
				elif is_in_group("Grass"):
					hpBar = partyHP.get_node("GrassHP")
					hpBar.critter = self
					atk_stage_increase()
					effects[status] -= 1
					#heal 1/16
					var heal = roundi(maxHP/16.0)
					if heal == 0:
						heal = 1
					if hp + heal >= maxHP:
						heal = maxHP - hp
					changeHP(heal)
					hpBar.updateHP()
					uiDescText.append(critterName + "'s healed for " + str(heal) + " health from being entangled")
					uiDescText.append(critterName + "'s attack is increased")
				else:
					uiDescText.append(critterName + " is unaffected from being entangled")
					status_multiplier = 1
					effects[status] -= 1
		elif effects[status] <= 0:
			status_multiplier = 1
	for i in partyHP.get_children():
		i.update_effects()
	


func level_up():
	level += 1
	var new_hp = float(hp)/float(maxHP)
	maxHP = ((2*base_hp)/100*level)+level+10
	new_hp = roundi(new_hp * maxHP)
	hp = new_hp
	defense = floor(floor((4*base_defense*level)/100)*2+5)
	exp = 0
	attack = floor( floor( ( (1.5 * base_attack) * level ) / 100 ) + 5 )
	hpBar.critter = self
	hpBar.updateHP()

func update_base_stats():
	print(base_hp, " base hp")
	hp = ((2*base_hp)/100*level)+level+10
	maxHP = ((2*base_hp)/100*level)+level+10
	
	defense = floor(floor((4*base_defense*level)/100)*2+5)
	current_defense = defense
	
	attack = floor( floor( ( (2 * base_attack) * level ) / 100 ) + 5 )
	current_attack = attack
	print(attack, " attack ", name)
	print(defense, " defense ", name)	
	print(hp, " hp ", name)
	
	hpBar.critter = self
	hpBar.updateHP()




func def_stage(stage):
	if stage < 0:
		current_defense = roundi(defense*(2.0/(2.0+(-1*stage*0.5))))
	elif stage > 0:
		current_defense = roundi(defense*((2.0+(stage*0.25))/2.0))
		
	
func def_stage_increase():
	if defense_stage >= 6:
		defense_stage = 6
		return true
	print(current_defense)
	defense_stage += 1
	defense_stage_rounds = 3
	def_stage(defense_stage)
	print(current_defense)
	effect_anim("definc")
	return false
	
func def_stage_decrease():
	if defense_stage <= -6:
		defense_stage = 6
		return true
	print(current_defense)
	defense_stage -= 1
	defense_stage_rounds = 3
	def_stage(defense_stage)
	print(current_defense)
	effect_anim("defdec")
	return false

func atk_stage_increase():
	if attack_stage >= 6:
		return true
		attack_stage = 6
	attack_stage += 1
	attack_stage_rounds = 3
	atk_stage(attack_stage)
	print(current_attack)
	effect_anim("atkinc")
	return false
func atk_stage_decrease():
	if attack_stage <= -6:
		attack_stage = -6
		return true
	attack_stage -= 1
	attack_stage_rounds = 3
	atk_stage(attack_stage)
	print(current_attack)
	effect_anim("atkdec")
	return false
	
func atk_stage(stage):
	if stage < 0:
		current_attack = roundi(attack*2.0/(2.0+(-1*stage*0.25)))
	elif stage >0:
		current_attack = roundi(attack*(2.0+(stage*0.25))/2.0)
func effect_anim(effect):
	if effect == "hit":
		hit.play("hit")
	elif effect == "atkinc":
		atkup.play("atkup")
	elif effect == "atkdec":
		atkdown.play("atkdown")
	elif effect == "definc":
		defup.play("defup")
	elif effect == "defdec":
		defdown.play("defdown")
	elif effect == "heal":
		heal.play("heal")

func changeHP(hpAmount):
	hp += hpAmount
	if hpAmount > 0:
		effect_anim("heal")
	elif hpAmount < 0:
		effect_anim("hit")
	if hp > maxHP:
		hp = maxHP
	if hp <= 0:
		battleMenu.downCritter(critterType)
		enemiesNode.critters.erase(self)
		self.visible = false
