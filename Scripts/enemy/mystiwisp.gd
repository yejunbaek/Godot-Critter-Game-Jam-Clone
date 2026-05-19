extends Node2D

@export var level := 1
var enemy_name := "Mystiwisp"
@export var enemy_type := "Grass"
@export var base_attack := 60
@export var current_attack := 45
var attack_stage = 0
var attack_stage_rounds = 0
@export var base_exp = 12
@export var attack = 65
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

@export var crit_rate = 0.2
@export var crit_damage = 1.2

@export var effects = {
	"Entangled":0,
	"Burned":0,
	"Soaked":0
}

var mode = 0

var enemy_critter = self

var status_multiplier = 1

var wave
var Class
var enemies

var priority := 0 

var partyHPNode
var enemyHPNode
var hpBar

var critical_hit = false

var uiTextNode
var battleScene
signal move_complete
var uiDescText = []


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
	
	if mode == 4:
		mode = 1
	else:
		mode += 1
	Class = get_parent()
	enemies = Class.get_parent()
	partyHPNode = enemies.get_parent().get_node("PartyHP")
	enemyHPNode = enemies.get_parent().get_node("EnemyHP")
	battleScene = enemies.get_parent()	
	uiTextNode = battleScene.get_node("UIText")
	uiDescText = []
	critical_hit = false
	
	verdantsblessing()
	
	if len(uiDescText) == 0:
		uiDescText.append(enemy_name + " skips its turn!")
	uiTextNode.get_node("DescText").typeText(uiDescText)
	await uiTextNode.get_node("DescText").done_typing
	await get_tree().create_timer(0.5).timeout
	emit_signal("move_complete")

func verdantsblessing():
	var Text = enemy_name + " uses Verdant's Blessing!"
	if mode == 1:
		Text += "\nMode 1: Healing"
		uiDescText.append(Text)
		mode1()
	elif mode == 2:
		Text += "\nMode 2: Defense Increase"
		uiDescText.append(Text)
		mode2()
	elif mode == 3:
		Text += "\nMode 3: Attack Increase"
		uiDescText.append(Text)
		mode3()
	elif mode == 4:
		Text += "\nMode 4: Guard Down"
		uiDescText.append(Text)
		mode4()
	
func get_power(power, critter, move_type):
	var damage = (2*level)/5
	damage = damage * power*current_attack
	damage = damage/critter.defense
	damage += 2
	damage = damage * enemies.type_interaction(move_type,critter.critterType)
	return roundi(damage)
	
func deal_damage(critter,damage):
	enemies.attack(enemy_critter,enemy_critter.position.x,position.y)
	critter.hp -= damage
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
		uiDescText.append("A CRITICAL HIT!")
		if roundi(dmg*crit_damage) == dmg:
			return dmg + 1
		return roundi(dmg * crit_damage)
	return roundi(dmg)


func mode1():
	var low_hp_critter = self
	var full_hp = 0
	var residue = 0
	for enemy in enemies.enemies:
		if enemy.current_hp == enemy.max_hp:
			full_hp += 1
		var low_hp1 = roundi(low_hp_critter.current_hp/low_hp_critter.max_hp)
		var low_hp2 = roundi(enemy.current_hp/enemy.max_hp)
		if low_hp1 > low_hp2:
			low_hp_critter = enemy
	var heal_amount = roundi(max_hp*0.2) 
	if heal_amount == 0:
		heal_amount = 1
	if low_hp_critter.current_hp + heal_amount > low_hp_critter.max_hp:
		residue = low_hp_critter.current_hp + heal_amount - low_hp_critter.max_hp
		if residue + current_hp >= max_hp:
			residue = max_hp - current_hp
		changeHP(residue)
		heal_amount = low_hp_critter.max_hp - low_hp_critter.current_hp

	if full_hp != len(enemies.enemies):
		low_hp_critter.changeHP(heal_amount)
		uiDescText.append(low_hp_critter.enemy_name + " is healed for " + str(heal_amount) + " health!")
	if residue > 0:
		uiDescText.append(enemy_name + " is healed for " + str(residue) + " health using the residue!")
	for i in enemyHPNode.get_children():
		i.updateHP()
		
func mode2():
	var low_def = self
	for enemy in enemies.enemies:
		if enemy.current_defense < low_def.current_defense:
			low_def = enemy
	if low_def.def_stage_increase():
		uiDescText.append(low_def.enemy_name + " is already at full stacks!")
	else:
		uiDescText.append(low_def.enemy_name + "'s defense is increased!")
func mode3():
	var low_atk = self
	for enemy in enemies.enemies:
		if enemy.current_attack < low_atk.current_attack:
			low_atk = enemy
	if low_atk.atk_stage_increase():
		uiDescText.append(low_atk.enemy_name + " is already at full stacks!")
	else:
		uiDescText.append(low_atk.enemy_name + "'s attack is increased!")	
func mode4():
	if def_stage_decrease():
		uiDescText.append(enemy_name + " is already at full stacks!")
	else:
		uiDescText.append(enemy_name + "'s defense is decreased!")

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
	
	mode = 0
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
