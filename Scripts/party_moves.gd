extends Node2D

var crit
var critter
var enemy
var move_type
var power
var damage
var hpBar
var used_move

var uiDescText = []


@onready var battleMenu = get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var enemies = battleScene.get_node("Enemies")
@onready var partyHPNode = battleScene.get_node("PartyHP")
@onready var enemyHPNode = battleScene.get_node("EnemyHP")

@onready var uiTextNode = battleScene.get_node("UIText")

#[damage, effect, stat boost up/down, heal]

func atk_move(new_crit, new_move, new_power, new_type_move, new_critter, targeted_critter):
	
	power = new_power
	crit = new_crit
	critter = new_critter
	enemy = targeted_critter
	used_move = new_move
	move_type = new_type_move
	
	uiDescText = []
	var overview = [0]
	
	var burn_roll = randf()	
	var burn_chance = 0.3
	
	var soak_roll = randf()
	var soak_chance = 0.3
	
	var entangle_roll = randf()
	var entangle_chance = 0.3
	
	damage = deal_damage()

	if new_move == "Fire Tail":
		burn_chance = 0.4
		var atk_boost_chance = 0.4
		var atk_boost_roll = randf()
		if burn_roll <= burn_chance:
			targeted_critter.effects["Burned"] =  3
			uiDescText.append(targeted_critter.enemy_name + " is burned!")
		if atk_boost_roll <= atk_boost_chance:
			if critter.atk_stage_increase():
				uiDescText.append(critter.critterName + "'s already at full stacks!")
			else:
				uiDescText.append(critter.critterName + "'s attack is increased!")
			
	elif new_move == "Nature's Blade":
		var vital_heal = 0.4
		if critter.is_red():
			vital_heal = 0.6
		if critter.is_orange():
			var heal_amount = roundi(damage * vital_heal)
			if critter.hp + heal_amount >= critter.maxHP:
				heal_amount = critter.maxHP - critter.hp
			if heal_amount == 0:
				heal_amount = 1
			critter.changeHP(heal_amount)
			if heal_amount != 0:
				uiDescText.append(critter.critterName + " healed for "+ str(heal_amount) +" health!")
			else:
				uiDescText.append(critter.critterName + " is already at full health!")
			update_critter_hp()
			
	elif new_move == "Scale Bash":
		var debuff_chance = randf()
		if debuff_chance <= 0.3:
			if targeted_critter.def_stage_decrease():
				uiDescText.append(targeted_critter.enemy_name +"'s already at max stacks!")
			else:
				uiDescText.append(targeted_critter.enemy_name + "'s defense is decreased!")
			if critter.def_stage_increase():
				uiDescText.append(critter.critterName + "'s already at full stacks!")
			else:
				uiDescText.append(critter.critterName + "'s defense is increased!")
	
		
	
	update_effects()
	battleMenu.uiDescText = uiDescText
	return damage
	
#heal, atk buff, def buff
func buff_move(new_move,buffer, targeted_critter):
	var uiDescText = []
	critter = targeted_critter
	uiDescText.append(buffer.critterName + " uses " +new_move + " on " + critter.critterName + "!")
	var heal_amount = 0
	#defense increase
	if new_move == "Burn Up":
		if critter.def_stage_increase():
			uiDescText.append(critter.critterName + "'s already at full stacks!")
		else:
			uiDescText.append(critter.critterName + "'s defense is increased!")
	elif new_move == "Vine Wall":
		if critter.def_stage_increase():
			uiDescText.append(critter.critterName + "'s already at full stacks!")
		else:
			uiDescText.append(critter.critterName + "'s defense is increased!")
	elif new_move == "Bubble Shield":
		if critter.def_stage_increase():
			uiDescText.append(critter.critterName + "'s already at full stacks!")
		else:
			uiDescText.append(critter.critterName + "'s defense is increased!")
		
	#if hit increase defense 
	elif new_move == "Nature's Shield":
		var def_chance = 0.6
		for enemy in enemies.enemies:
			var def_rand = randf()
			if def_rand <= def_chance:
				def_chance -= 0.1
				if critter.def_stage_increase():
					uiDescText.append(critter.critterName + "'s already at full stacks!")
				else:
					uiDescText.append(critter.critterName + "'s defense increased!")
				if enemy.def_stage_decrease():
					uiDescText.append(critter.critterName + "'s already at full stacks!")
				else:
					uiDescText.append(enemy.enemy_name + "'s defense is decreased!")

				
	
	#atk increase
	elif new_move == "Flame Fuel":
		if critter.atk_stage_increase():
			uiDescText.append(critter.critterName + "'s already at full stacks!")
		else:
			uiDescText.append(critter.critterName + "'s attack is increased!")
	#heal
	elif new_move == "Kindle Kiss":
		if critter.healing_stage == 0:
			critter.healing_stage = 3
			uiDescText.append(critter.critterName + " lights the flame!")
		
		
		
	elif new_move == "Life Dew":
		heal_amount = roundi(critter.maxHP * 0.25)
		if heal_amount == 0:
			heal_amount = 1
		if critter.hp + heal_amount >= critter.maxHP:
			heal_amount = critter.maxHP - critter.hp
		critter.changeHP(heal_amount)
		if heal_amount != 0:
			uiDescText.append(critter.critterName + " healed for "+ str(heal_amount) +" health!")
		else:
			uiDescText.append(critter.critterName + " is already at full health!")
		update_critter_hp()
		
	elif new_move == "Mist Heal":
		heal_amount = roundi(critter.maxHP * 0.3)
		if heal_amount == 0:
			heal_amount = 1
		if critter.hp + heal_amount >= critter.maxHP:
			heal_amount = critter.maxHP - critter.hp
		critter.changeHP(heal_amount)
		if heal_amount != 0:
			uiDescText.append(critter.critterName + " healed for "+ str(heal_amount) +" health!")
		else:
			uiDescText.append(critter.critterName + " is already at full health!")
		update_critter_hp()
		
	elif new_move == "Cleansing Ember":
		targeted_critter.effects["Burned"] = 0
		targeted_critter.effects["Soaked"] = 0
		targeted_critter.effects["Entangled"] = 0
		targeted_critter.defense_stage = 0
		targeted_critter.attack_stage = 0
		uiDescText.append(critter.critterName + " is cleansed from all impurities!")

	elif new_move == "Ocean's Grace":
		targeted_critter.effects["Burned"] = 0
		targeted_critter.effects["Soaked"] = 0
		targeted_critter.effects["Entangled"] = 0
		targeted_critter.defense_stage = 0
		targeted_critter.attack_stage = 0
		uiDescText.append(critter.critterName + " is cleansed from all impurities!")
	
	elif new_move == "Nature's Cure":
		targeted_critter.effects["Burned"] = 0
		targeted_critter.effects["Soaked"] = 0
		targeted_critter.effects["Entangled"] = 0
		targeted_critter.defense_stage = 0
		targeted_critter.attack_stage = 0
		uiDescText.append(critter.critterName + " is cleansed from all impurities!")
		
		
	update_effects()
	battleMenu.uiDescText = uiDescText


func effect_move(new_move, new_critter, targeted_critter):
	uiDescText = []
	critter = new_critter
	enemy = targeted_critter
	
	var effect_chance = 0.4
	var effect_roll = randf()
	
	if new_move == "Screech":
		if enemy.def_stage_decrease():
			uiDescText.append(enemy.enemy_name + "'s already at full stacks!")
		else:
			uiDescText.append(enemy.enemy_name + "'s defense is decreased!")
	
	if new_move == "Howl":
		if enemy.atk_stage_decrease():
			uiDescText.append(enemy.enemy_name + "'s already at full stacks!")
		else:
			uiDescText.append(enemy.enemy_name + "'s attack is decreased!")
	
	if new_move == "Blazing Erosion":
		if enemy.atk_stage_decrease():
			uiDescText.append(enemy.enemy_name + "'s already at full stacks!")
		else:
			uiDescText.append(enemy.enemy_name + "'s attack is decreased!")
		if effect_roll < effect_chance:
			enemy.effects["Burned"] = 3
			uiDescText.append(enemy.enemy_name + " is burned!")
	
	if new_move == "Thorn Pierce":
		if enemy.atk_stage_decrease():
			uiDescText.append(enemy.enemy_name + "'s already at full stacks!")
		else:
			uiDescText.append(enemy.enemy_name + "'s attack is decreased!")
		if effect_roll < effect_chance:
			enemy.effects["Entangled"] = 3
			uiDescText.append(enemy.enemy_name + " is entangled!")
	
	if new_move == "Corrosive Spray":
		if enemy.def_stage_decrease():
			uiDescText.append(enemy.enemy_name + "'s already at full stacks!")
		else:
			uiDescText.append(enemy.enemy_name + "'s defense is decreased!")
		if effect_roll < effect_chance:
			enemy.effects["Soaked"] = 3
			uiDescText.append(enemy.enemy_name + " is soaked!")
	
	elif new_move == "Burn":
		enemy.effects["Burned"] = 3
		uiDescText.append(enemy.enemy_name + " is burned!")
	elif new_move == "Soak":
		enemy.effects["Soaked"] = 3
		uiDescText.append(enemy.enemy_name + " is soaked!")
	elif new_move == "Entangle":
		enemy.effects["Entangled"] = 3
		uiDescText.append(enemy.enemy_name + " is entangled!")
		
		
	update_effects()
	battleMenu.uiDescText = uiDescText




func deal_damage():
	var baseAttack = (2*critter.level)/5
	baseAttack = baseAttack * power * critter.attack
	baseAttack = baseAttack/enemy.current_defense
	baseAttack += 2
	
	print("-+-+-+-+-+-")
	print(move_type)
	print(enemy)
	print(enemy.enemy_type)
	
	baseAttack = roundi(baseAttack * battleMenu.type_interaction(move_type,enemy.enemy_type) * critter.status_multiplier)
	if crit:
		if roundi(baseAttack * 1.2) == baseAttack:
			baseAttack += 1
		else:
			baseAttack *= 1.2
	baseAttack = roundi(baseAttack)
	
	# typing into ui text
	
	
	
	uiDescText.append(critter.critterName + " uses " + used_move + " on " + enemy.enemy_name + " for " + str(baseAttack) + " damage!")
	if crit:
		uiDescText.append("A CRITICAL HIT!")
	if battleMenu.type_interaction(battleMenu.moves[used_move][1],enemy.enemy_type) == 2:
		uiDescText.append("IT'S SUPER EFFECTIVE!")
	if battleMenu.type_interaction(battleMenu.moves[used_move][1],enemy.enemy_type) == 0.5:
		uiDescText.append("It's not very effective...")
		
	return baseAttack

func update_critter_hp():
	if critter.critterType == "Fire":
		hpBar = partyHPNode.get_node("FireHP")
	if critter.critterType == "Grass":
		hpBar = partyHPNode.get_node("GrassHP")
	if critter.critterType == "Water":
		hpBar = partyHPNode.get_node("WaterHP")
	
	hpBar.critter = critter
	hpBar.updateHP()
	
func update_enemy_hp():
	for i in enemyHPNode.get_children():
			i.updateHP()
	
func update_effects():
	for i in enemyHPNode.get_children():
		i.update_effects()
	if critter.critterType == "Fire":
		hpBar = partyHPNode.get_node("FireHP")
	if critter.critterType == "Grass":
		hpBar = partyHPNode.get_node("GrassHP")
	if critter.critterType == "Water":
		hpBar = partyHPNode.get_node("WaterHP")
	hpBar.critter = critter
	hpBar.update_effects()
