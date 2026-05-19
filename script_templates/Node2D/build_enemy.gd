extends Node2D

@export var level := 100
var enemy_name := ""
@export var enemy_type := ""
@export var base_attack := 60
@export var current_attack := 45

@export var base_hp := 50
@export var max_hp := 50
@export var current_hp := 50

@export var base_defense := 60
@export var current_defense := 60
@export var type_interaction = 0

@export var crit_rate = 0.2
@export var crit_damage = 1.2

@export var effects = []


var Class
var enemies

var priority := 0 

var partyHPNode
var enemyHPNode
var hpBar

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
	

func _ready() -> void:
	
	current_hp = ((2*base_hp)/100*level)+level+10
	max_hp = ((2*base_hp)/100*level)+level+10
	
	current_defense = floor(floor((4*base_defense*level)/100)+5)

	
	current_attack = floor( floor( ( (2 * base_attack) * level ) / 100 ) + 5 )
	
func get_power(power, critter, move_type):
	var damage = (2*level)/5
	damage = damage * power*base_attack
	damage = damage/critter.defense
	damage += 2
	damage = damage * enemies.type_interaction(move_type,critter.critterType)
	return roundi(damage)

func crit_hit(dmg):
	var critChance = randf()
	if critChance <= crit_rate:
		print("CRIT HIT")
		if roundi(dmg*crit_damage) == dmg:
			return dmg + 1
		return roundi(dmg * crit_damage)
	return dmg

func deal_damage(critter,damage):
	critter.hp -= damage
	if critter.critterType == "Fire":
		hpBar = partyHPNode.get_node("FireHP")
	if critter.critterType == "Grass":
		hpBar = partyHPNode.get_node("GrassHP")
	if critter.critterType == "Water":
		hpBar = partyHPNode.get_node("WaterHP")
	
	hpBar.critter = critter
	hpBar.updateHP()
