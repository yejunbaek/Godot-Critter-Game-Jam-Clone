extends Node2D

@export var level := 1
var enemy_name := "Scarfin"
@export var enemy_type := "Water"
@export var base_attack := 60
@export var attack := 50
@export var current_attack := 45

@export var base_exp = 12
var attack_stage = 0
var attack_stage_rounds = 0

@export var base_hp := 50
@export var max_hp := 50
@export var current_hp := 50
@onready var hit: AnimatedSprite2D = $Hit
@onready var atkup: AnimatedSprite2D = $atkup
@onready var defup: AnimatedSprite2D = $defup
@onready var defdown: AnimatedSprite2D = $defdown
@onready var heal: AnimatedSprite2D = $heal
@onready var atkdown: AnimatedSprite2D = $atkdown

@export var defense := 80
@export var defense_stage = 0
var defense_stage_rounds = 0
@export var base_defense := 60
@export var current_defense := 60
@export var type_interaction = 0

@export var crit_rate = 0.4
@export var crit_damage = 1.2

@export var effects = {
	"Entangled":0,
	"Burned":0,
	"Soaked":0
}

var enemy_critter = self

var critical_hit = false

var uiTextNode
var battleScene
signal move_complete
var uiDescText = []


var status_multiplier = 1

var wave
var Class
var enemies

var priority := 0 

var partyHPNode
var enemyHPNode
var hpBar
var critter

var target_count = 0


func is_red():
	if current_hp > max_hp*0.30:
		return false
	return true
func is_orange():
	if current_hp > max_hp*0.50:
		return false
	return true
	
func set_priority(new_prio):
	priority = new_prio	
	
	
	
func action():
	Class = get_parent()
	enemies = Class.get_parent()
	partyHPNode = enemies.get_parent().get_node("PartyHP")
	enemyHPNode = enemies.get_parent().get_node("EnemyHP")	
	battleScene = enemies.get_parent()	
	uiTextNode = battleScene.get_node("UIText")
	uiDescText = []
	critical_hit = false
	target_count -= 1
	oceanspredator()
	await get_tree().create_timer(0.5).timeout
	if len(uiDescText) == 0:
		uiDescText.append(enemy_name + " skips its turn!")
	uiTextNode.get_node("DescText").typeText(uiDescText)
	await uiTextNode.get_node("DescText").done_typing
	await get_tree().create_timer(0.5).timeout
	emit_signal("move_complete")

	
func increase_crit(stage):
	crit_rate += roundi(2/(stage+3))
	crit_damage += 0.2
func oceanspredator():
	if target_count <= 0 or critter.hp <= 0:
		uiDescText.append(enemy_name + " is targeting a critter!")
		crit_rate = 0.4
		crit_damage = 1.2
		target_count = 3
		critter = Class.attack_prio(enemy_type)
		uiDescText.append(enemy_name + " targets " + critter.critterName + "!")
	current_attack = attack
	increase_crit(target_count)
	aquafang(critter)

func aquafang(crtr):
	critter = crtr
	var power = 2
	var move_type = "Water"
	var damage = get_power(power, critter, move_type)
	var dmg = crit_hit(damage)
	uiDescText.append(enemy_name + " uses Aqua Fang on " + critter.critterName + " for " + str(dmg) + " damage!")
	if critical_hit:
		uiDescText.append("A CRITICAL HIT!")
	if enemies.type_interaction(move_type,critter.critterType) == 2:
		uiDescText.append("It's SUPER EFFECTIVE!")
	elif enemies.type_interaction(move_type,critter.critterType) == 0.5:
		uiDescText.append("It's not very effective...")
	#var debuff_chance = 0.3
	#var debuff_roll = randf()
	#
	#if debuff_roll < debuff_chance:
		#if critter.atk_stage_decrease():
			#uiDescText.append(critter.critterName + " is already at full stacks!")
		#else:
			#uiDescText.append(critter.critterName + "'s attack is decreased!")
		#if critter.def_stage_decrease():
			#uiDescText.append(critter.critterName + " is already at full stacks!")
		#else:
			#uiDescText.append(critter.critterName + "'s defense is decreased!")
	enemies.attack(enemy_critter,enemy_critter.position.x,position.y)
	deal_damage(critter,dmg)
	var soak_chance = randf()
	if soak_chance < 0.4:
		uiDescText.append(critter.critterName + " is soaked!")
		critter.effects["Soaked"] = 3

	
func get_power(power, critter, move_type):
	var damage = (2*level)/5
	damage = damage * power*current_attack
	damage = damage/critter.defense
	damage += 2
	damage = damage * enemies.type_interaction(move_type,critter.critterType)
	return roundi(damage)
	
func deal_damage(critter,damage):
	enemies.attack(enemy_critter,enemy_critter.position.x,position.y)
	critter.changeHP(-damage)
	if critter.critterType == "Fire":
		hpBar = partyHPNode.get_node("FireHP")
	if critter.critterType == "Grass":
		hpBar = partyHPNode.get_node("GrassHP")
	if critter.critterType == "Water":
		hpBar = partyHPNode.get_node("WaterHP")
	
	hpBar.critter = critter
	hpBar.updateHP()


func crit_hit(dmg):
	var critChance = randf()
	if critChance <= crit_rate:
		critical_hit = true
		if roundi(dmg*crit_damage) == dmg:
			return dmg + 1
		return roundi(dmg * crit_damage)
	return roundi(dmg)


func set_stats(wave):
	level = roundi(1 + 1.2 * (wave - 1)**1.1)
	var level_range = roundi(level*0.05)
	if level_range == 0:
		level_range = 1
	var rand_level = randi_range(-1*level_range,level_range)
	level += rand_level
	if level <= 0:
		level = 1
	current_hp = ((2*base_hp)/100*level)+level+10
	max_hp = ((2*base_hp)/100*level)+level+10
	
	defense = floor(floor((4*base_defense*level)/100)*2+5)
	current_defense = defense
	
	attack = floor( floor( ( (1.5 * base_attack) * level ) / 100 ) + 5 )
	current_attack = attack
	
	attack_stage = 0
	attack_stage_rounds = 0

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
	Class.effect_anim(self,"definc")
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
	Class.effect_anim(self,"defdec")
	return false

func atk_stage_increase():
	if attack_stage >= 6:
		return true
		attack_stage = 6
	attack_stage += 1
	attack_stage_rounds = 3
	atk_stage(attack_stage)
	print(current_attack)
	Class.effect_anim(self,"atkinc")
	return false
func atk_stage_decrease():
	if attack_stage <= -6:
		attack_stage = -6
		return true
	attack_stage -= 1
	attack_stage_rounds = 3
	atk_stage(attack_stage)
	print(current_attack)
	Class.effect_anim(self,"atkdec")
	return false
	
func atk_stage(stage):
	if stage < 0:
		current_attack = roundi(attack*2.0/(2.0+(-1*stage*0.25)))
	elif stage >0:
		current_attack = roundi(attack*(2.0+(stage*0.25))/2.0)



func changeHP(hpAmount):
	current_hp += hpAmount
	if hpAmount > 0:
		Class.effect_anim(self,"heal")
	elif hpAmount < 0:
		Class.effect_anim(self,"hit")
	if current_hp > max_hp:
		current_hp = max_hp
func spawned():
	Class = get_parent()
	enemies = Class.get_parent()
	partyHPNode = enemies.get_parent().get_node("PartyHP")
	
	battleScene = enemies.get_parent()	
	uiTextNode = battleScene.get_node("UIText")
