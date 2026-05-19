extends Node2D

@export var level := 1
var enemy_name := "Nullvyrn"
@export var enemy_type := "Normal"
@export var base_attack := 100
@export var current_attack := 100
@export var base_exp = 30

@export var base_hp := 100
@export var max_hp := 100
@export var current_hp := 100

var uiTextNode
var battleScene
signal move_complete
var uiDescText = []


@export var base_defense := 80
@export var current_defense := 1
@export var type_interaction = 0
@export var defense := 80
@export var defense_stage = 0
var defense_stage_rounds = 0
@export var attack = 65
@export var crit_rate = 0.2
@export var crit_damage = 1.2

@export var effects = {
	"Entangled":0,
	"Burned":0,
	"Soaked":0
}

@onready var hit: AnimatedSprite2D = $Hit
@onready var atkup: AnimatedSprite2D = $atkup
@onready var defup: AnimatedSprite2D = $defup
@onready var defdown: AnimatedSprite2D = $defdown
@onready var heal: AnimatedSprite2D = $heal
@onready var atkdown: AnimatedSprite2D = $atkdown


@onready var meteor: AnimatedSprite2D = $meteor


@onready var Normal: AnimatedSprite2D = $normal
@onready var Grass: AnimatedSprite2D = $grass
@onready var Fire: AnimatedSprite2D = $fire
@onready var Water: AnimatedSprite2D = $water


@onready var timer: Timer = $Timer

@onready var fireball_fire_critter: AnimatedSprite2D = $FireballFireCritter
@onready var fireball_grass_critter: AnimatedSprite2D = $FireballGrassCritter
@onready var fire_ball_water_critter: AnimatedSprite2D = $FireBallWaterCritter
@onready var waterball_grass_critter: AnimatedSprite2D = $WaterballGrassCritter
@onready var waterball_fire_critter: AnimatedSprite2D = $WaterballFireCritter
@onready var waterball_water_critter: AnimatedSprite2D = $WaterballWaterCritter
@onready var leaf_fire_critter: AnimatedSprite2D = $LeafFireCritter
@onready var leaf_grass_critter: AnimatedSprite2D = $LeafGrassCritter
@onready var leaf_water_critter: AnimatedSprite2D = $LeafWaterCritter

var camera

var stage = 1

var elementarr_pos = 0

var current_element

var enemy_critter = self

var attack_stage = 0
var attack_stage_rounds = 0

var Class
var enemies

var priority := 0 

var partyHPNode
var enemyHPNode
var hpBar

var multiplier = 2

var critical_hit = false

var status_multiplier = 1




func is_red():
	if current_hp > (max_hp*0.30):

		return false
	return true
func is_orange():
	if current_hp > max_hp*0.50:
		return false
	return true


var boost_chance
var change_turns = 2

var transformed = false
signal meteorMove
signal strike_move

var meteorCounter = 3
var bossTransition

func action():	
	if meteorCounter > 0:
		meteorCounter -= 1
	transformed = false
	Class = get_parent()
	enemies = Class.get_parent()
	partyHPNode = enemies.get_parent().get_node("PartyHP")
	enemyHPNode = enemies.get_parent().get_node("EnemyHP")
	camera = enemies.get_parent().get_node("Camera")
	battleScene = enemies.get_parent()	
	bossTransition = battleScene.get_node("Transitions")
	uiTextNode = battleScene.get_node("UIText")
	uiDescText = []
	critical_hit = false
	if change_turns == 0:
		stage += 1
		metamorphosis()
		if transformed:
			await get_tree().create_timer(2.5).timeout
		change_turns = 2
	else:
		change_turns -= 1
	var heal_chance = 0.1
	var heal_roll = randf()
	var meteor_chance = 0.6
	var meteor_roll = randf()

	if is_red():
		heal_chance = 0.6
		if heal_roll < heal_chance:
			lunarGrace()
		else:
			if meteor_chance < meteor_roll and meteorCounter == 0:
				midnightMeteor()
				await meteorMove
				await get_tree().create_timer(.5).timeout
			else:
				moonlitStrike()
				await strike_move
				await get_tree().create_timer(.5).timeout
	elif is_orange():
		heal_chance = 0.4
		if heal_roll < heal_chance:
			lunarGrace()
		else:
			if meteor_chance < meteor_roll and meteorCounter == 0:
				midnightMeteor()
				await meteorMove
				await get_tree().create_timer(.5).timeout
			else:
				moonlitStrike()
				await strike_move
				await get_tree().create_timer(.5).timeout
	else:
		if heal_roll < heal_chance:
			lunarGrace()
		else:
			if meteor_chance < meteor_roll and meteorCounter == 0:
				midnightMeteor()
				await meteorMove
				await get_tree().create_timer(.5).timeout
			else:
				moonlitStrike()
				await strike_move
				await get_tree().create_timer(.5).timeout
	
	uiTextNode.get_node("DescText").typeText(uiDescText)
	await uiTextNode.get_node("DescText").done_typing
	
	emit_signal("move_complete")
	print("HELLO")

	
	
func set_priority(new_prio):
	priority = new_prio


func metamorphosis():
	
	
	
	
	print(stage , " stage")
	if stage == 0:
		enemy_type = "Normal"
		add_to_group("Normal")
	elif stage == 1:
		enemy_type = "Water"
		remove_from_group("Normal")
		add_to_group("Water")
		Normal.play("transform")
		transformed = true
		uiDescText.append(enemy_name + " changed its type to " + enemy_type)
		await Normal.animation_finished
		Normal.visible = false
		Water.visible = true
		Water.play("Idle")
		
	elif stage == 2:
		enemy_type = "Grass"
		remove_from_group("Water")
		add_to_group("Grass")
		Water.play("transform")
		transformed = true
		uiDescText.append(enemy_name + " changed its type to " + enemy_type)
		await Water.animation_finished
		Water.visible = false
		Grass.visible = true
		Grass.play("Idle")

	elif stage == 3:
		enemy_type = "Fire"
		remove_from_group("Grass")
		add_to_group("Fire")
		Grass.play("transform")
		transformed = true
		uiDescText.append(enemy_name + " changed its type to " + enemy_type)
		await Grass.animation_finished
		Grass.visible = false
		Fire.visible = true
		Fire.play("Idle")
	elif stage == 4:
		stage = 0
		remove_from_group("Fire")
		Fire.visible = false
		Fire.stop()
		transformed = true
		bossTransition.set_next_animation(true)
		await get_tree().create_timer(1).timeout
		bossTransition.set_next_animation(false)
		
		Normal.visible = true
		enemy_type = "Normal"
		add_to_group("Normal")
		Normal.play("Idle")
		stage = 0
		uiDescText.append(enemy_name + " changed its type to " + enemy_type)
	for i in enemyHPNode.get_children():
		i.show_type(enemy_type)
		
func moonlitStrike():
	var soak = false
	var burn = false
	var entangle = false
	var atk = false
	var def = false
	var power = 6
	var critter
	var time
	
	var move_type = enemy_type
	print(move_type)
	critter = Class.attack_prio(move_type)
	var damage = get_power(power, critter, move_type)
	var dmg = crit_hit(damage)
	if enemy_type == "Fire":
		time = 1.5
		
		var burn_chance = 0.4
		var burn_roll = randf()
		
		uiDescText.append(enemy_name + " uses Midnight's Blaze on " + critter.critterName)
		if critter.is_in_group("Fire"):
			fireball_fire_critter.play("default")
			await fireball_fire_critter.animation_finished
		elif critter.is_in_group("Grass"):
			fireball_grass_critter.play("default")
			await fireball_grass_critter.animation_finished
		elif critter.is_in_group("Water"):
			fire_ball_water_critter.play("default")
			await fire_ball_water_critter.animation_finished
		if burn_roll < burn_chance:
			burn = true
	elif enemy_type == "Grass":
		var entangle_chance = 0.4
		var entangle_roll = randf()
		time = 1.5
		if critter.is_in_group("Fire"):
			leaf_fire_critter.play("default")
			await leaf_fire_critter.animation_finished
		elif critter.is_in_group("Grass"):
			leaf_grass_critter.play("default")
			await leaf_grass_critter.animation_finished
		elif critter.is_in_group("Water"):
			leaf_water_critter.play("default")
			await leaf_water_critter.animation_finished
		uiDescText.append(enemy_name + " uses Shadow Leaf on " + critter.critterName)
		if entangle_roll < entangle_chance:
			entangle = true
	elif enemy_type == "Water":
		var soak_roll = randf()
		var soak_chance = 0.4
		time = 1.5
		if critter.is_in_group("Fire"):
			waterball_fire_critter.play("default")
			await waterball_fire_critter.animation_finished
		elif critter.is_in_group("Grass"):
			waterball_grass_critter.play("default")
			await waterball_grass_critter.animation_finished
		elif critter.is_in_group("Water"):
			waterball_water_critter.play("default")
			await waterball_water_critter.animation_finished
		uiDescText.append(enemy_name + " uses Lunar's Tide on " + critter.critterName)
		if soak_roll < soak_chance:
			soak = true
	elif enemy_type == "Normal":
		#var debuff_chance = 0.3
		#var debuff_roll = randf()
		#
		#if debuff_roll > debuff_chance:
			#if critter.atk_stage_decrease():
				#uiDescText.append(critter.critterName + " is already at full stacks!")
			#else:
				#uiDescText.append(critter.critterName + "'s attack is decreased!")
			#if critter.def_stage_decrease():
				#uiDescText.append(critter.critterName + " is already at full stacks!")
			#else:
				#uiDescText.append(critter.critterName + "'s defense is decreased!")
		
		uiDescText.append(enemy_name + " uses Moonlit Strike on " + critter.critterName)
		enemies.attack(enemy_critter,enemy_critter.position.x,position.y)
		
		
		
	uiDescText.append("It dealt " + str(dmg) + " damage!")
	if critical_hit:
		uiDescText.append("A CRITICAL HIT!")
	if enemies.type_interaction(move_type,critter.critterType) == 2:
		uiDescText.append("It's SUPER EFFECTIVE!")
	elif enemies.type_interaction(move_type,critter.critterType) == 0.5:
		uiDescText.append("It's not very effective...")
	deal_damage(critter,dmg)
	
	if burn:
		critter.effects["Burned"] = 3
		uiDescText.append(critter.critterName + " is burned!")
	if entangle:
		critter.effects["Entangled"] = 3
		uiDescText.append(critter.critterName + " is entangled!")
	if soak:
		critter.effects["Soaked"] = 3
		uiDescText.append(critter.critterName + " is soaked!")
	if atk:
		if atk_stage_increase():
			uiDescText.append(critter.critterName + " already has full stacks!")
		else:
			uiDescText.append(critter.critterName + "'s attack is increased!")
	if def:
		if def_stage_increase():
			uiDescText.append(critter.critterName + " already has full stacks!")
		else:
			uiDescText.append(critter.critterName + "'s defense is increased!")
	await get_tree().create_timer(.5).timeout
	emit_signal("strike_move")


func midnightMeteor():
	meteorCounter = 3
	
	var partyNode = enemies.get_parent().get_node("Party")
	
	var power = 5
	var critter
	var move_type = "Normal"
	critter = Class.attack_prio(move_type)
	if critter == null: return
	var damage = get_power(power, critter, move_type)
	var dmg = crit_hit(damage)
	uiDescText.append(enemy_name + " uses Midnight Meteor!")
	uiDescText.append(enemy_name + " targets " + critter.critterName + "!")
	uiTextNode.get_node("DescText").typeText(uiDescText)
	await uiTextNode.get_node("DescText").done_typing
	await get_tree().create_timer(.5).timeout
	uiDescText.clear()
	camera.new_offset(Vector2(100,20))
	camera.add(0.3)
	camera.add(0.3)
	camera.add(0.3)
	camera.add(0.3)
	
	uiDescText.append(critter.critterName + " is hit for " + str(dmg) + " damage!")
	if critical_hit:
		uiDescText.append("A CRITICAL HIT!")
	if enemies.type_interaction(move_type,critter.critterType) == 2:
		uiDescText.append("It's SUPER EFFECTIVE!")
	elif enemies.type_interaction(move_type,critter.critterType) == 0.5:
		uiDescText.append("It's not very effective...")
	#var debuff_chance = 0.3
	#var debuff_roll = randf()
	#
	#if debuff_roll > debuff_chance:
		#if critter.atk_stage_decrease():
			#uiDescText.append(critter.critterName + " is already at full stacks!")
		#else:
			#uiDescText.append(critter.critterName + "'s attack is decreased!")
		#if critter.def_stage_decrease():
			#uiDescText.append(critter.critterName + " is already at full stacks!")
		#else:
			#uiDescText.append(critter.critterName + "'s defense is decreased!")
	print(name, " uses BLACK HOLE on ", critter.critterName, " for ", str(dmg), " damage")
	#deal damage
	deal_damage(critter,dmg)
	for i in partyNode.get_children():
		if i.name != "Pointer" and i.hp > 0 and i != critter:
			damage = roundi(get_power(power, i, move_type)*0.7)
			dmg = crit_hit(damage)
			uiDescText.append(i.critterName + " is hit for " + str(dmg) + " damage!")
			if critical_hit:
				uiDescText.append("A CRITICAL HIT!")
			if enemies.type_interaction(move_type,critter.critterType) == 2:
				uiDescText.append("It's SUPER EFFECTIVE!")
			elif enemies.type_interaction(move_type,critter.critterType) == 0.5:
				uiDescText.append("It's not very effective...")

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
			deal_damage(i,dmg)
			
	
	meteor.play("meteor")
	emit_signal("meteorMove")


func lunarGrace():
	var heal_amount
	uiDescText.append(enemy_name + " uses Lunars Grace!")
	if is_red():
		heal_amount = roundi((max_hp - current_hp)*0.6)
		if current_hp + heal_amount > max_hp:
			heal_amount = max_hp - current_hp
	elif is_orange():
		heal_amount = roundi((max_hp - current_hp)*0.4)
		if current_hp + heal_amount > max_hp:
			heal_amount = max_hp - current_hp
	else:
		heal_amount = roundi((max_hp - current_hp)*0.2)
		if heal_amount == 0:
			heal_amount = 1
		if current_hp + heal_amount > max_hp:
			heal_amount = max_hp - current_hp
	if heal_amount != 0:
		uiDescText.append(enemy_name + " heals for " + str(heal_amount) + " health!")	
		changeHP(heal_amount)
	else:
		uiDescText.append(enemy_name + " is already at full health!")	
	var cleanse_chance = 0.5
	var cleanse_roll = randf()
	if cleanse_roll < cleanse_chance:
		effects["Burned"] = 0
		effects["Soaked"] = 0
		effects["Entangled"] = 0
		if attack_stage < 0:
			attack_stage = 0
		if defense_stage < 0:
			defense_stage = 0
		uiDescText.append(enemy_name + " cleanses all impurities!")
		
	for i in enemyHPNode.get_children():
		i.updateHP()
		

	
	
	

			
func get_power(power, critter, move_type):
	var damage = (2*level)/5
	damage = damage * power*base_attack
	damage = damage/critter.defense
	damage += 2
	damage = damage * enemies.type_interaction(move_type,critter.critterType)
	return roundi(damage)

func deal_damage(critter,damage):
	critter.changeHP(-damage)
	if critter.critterType == "Fire":
		hpBar = partyHPNode.get_node("FireHP")
	if critter.critterType == "Grass":
		hpBar = partyHPNode.get_node("GrassHP")
	if critter.critterType == "Water":
		hpBar = partyHPNode.get_node("WaterHP")
	
	print(hpBar)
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

func set_stats(wave):
	remove_from_group("Fire")
	remove_from_group("Grass")
	remove_from_group("Water")
	add_to_group("Normal")
	level = roundi(20 *wave/10)
	current_hp = ((2*base_hp)/100*level)+level+10
	max_hp = ((2*base_hp)/100*level)+level+10
	
	defense = floor(floor((4*base_defense*level)/100)*2+5)
	current_defense = defense
	
	attack = floor( floor( ( (1.5 * base_attack) * level ) / 100 ) + 5 )
	current_attack = attack

	attack_stage = 0
	attack_stage_rounds = 0
	
	meteorCounter = 1
	change_turns = 2
	status_multiplier = 1
	elementarr_pos = 0
	
	stage = 0
	current_element = Normal	
	multiplier = 2
	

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
