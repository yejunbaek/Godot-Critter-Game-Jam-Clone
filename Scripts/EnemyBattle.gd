extends Node2D
var random_num = randf()
var alive_enemies = 0
var enemies = []
var priority := 1



@onready var battleScene = get_parent()
@onready var battleMenu = battleScene.get_node("BattleMenu")
@onready var partyNode = battleScene.get_node("Party")
@onready var enemyNode = battleScene.get_node("Enemies")

@onready var grass_critter: Node2D = $"../Party/GrassCritter"
@onready var water_critter: Node2D = $"../Party/WaterCritter"
@onready var fire_critter: Node2D = $"../Party/FireCritter"
@onready var uiTextNode = battleScene.get_node("UIText")

@onready var critters = [grass_critter,water_critter,fire_critter]

@onready var timer: Timer = $Timer
var wait_time
@onready var enemyHPNode = battleScene.get_node("EnemyHP").get_children()
@onready var partyHPNode = battleScene.get_node("PartyHP").get_children()



func enemy_dead():
	alive_enemies -= 1
	for enemy in enemies:
		if enemy.current_hp <= 0:
			enemies.erase(enemy)
			enemy.queue_free()
	print("enemies lefts: ", alive_enemies)
	if alive_enemies <= 0:
		battleMenu.fireTurn = false
		battleMenu.waterTurn = false
		battleMenu.grassTurn = false

		await battleMenu.enemy_dead
		print("spawning new wave")
		battleScene.spawnWave()
		battleMenu.get_node("WaveIntermissionUI").startIntermission()


func enemy_turn():
	partyNode.get_node("Pointer").visible = false
	enemyNode.get_node("Pointer").visible = false
	
	await get_tree().create_timer(.5).timeout
	if len(critters) == 0:
		battleScene.get_node("GameOverUI").showUI()
		return 
	var red_count = 0
	var orange_count =0
	
	var heal_chance = 0.4
	var tank_chance = 0.3
	
	var uiDescText = []
	
	for critter in critters:
		critter.is_targeted = false

	if alive_enemies == 0: return
	priority = 1
	for enemy in enemies:
			if enemy.is_red() and priority <= alive_enemies:
				red_count += 1
			elif enemy.is_orange() and priority <= alive_enemies:
				orange_count += 1
	if red_count/alive_enemies > 0.5:
		heal_chance = 0.8
		tank_chance = 0.5
	elif red_count/alive_enemies <= 0.5:
		heal_chance = 0.7
		tank_chance = 0.4
	elif orange_count > 0:
		heal_chance = 0.6
		
	random_num = randf()
	for enemy in enemies:
		if enemy.is_in_group("Healer") and enemy.priority == 0:
			if random_num < heal_chance:
				enemy.set_priority(priority)
				priority += 1	
	random_num = randf()
	for enemy in enemies:
		if enemy.is_in_group("Tanker") and enemy.priority == 0:
			if random_num < tank_chance:
				enemy.set_priority(priority)
				priority += 1
		#make it so that it only prio healer if in red
		#later make it so that if its in yellow then prio healer or tank
		#if there is an attacker and in yellow or higher prio buffer
	
	if priority <= alive_enemies:
		for enemy in enemies:
			if enemy.priority == 0:
				enemy.set_priority(priority)
				priority += 1

		
	var temp_arr = enemies

	for i in range(len(enemies)):
		for enemy in temp_arr:
			if enemy.priority == (i+1):
				enemies.erase(enemy)
				enemies.insert(i,enemy)
				break
	for enemy in enemies:
		for status in enemy.effects:
			if enemy.effects[status] > 0:
				if status == "Burned":
					if enemy.is_in_group("Grass") or enemy.is_in_group("Normal"):
						print(enemy.enemy_name, " burned")
						enemy.atk_stage_decrease()
						
						enemy.effects[status] -= 1
						#1/16 dmg
						var dmg = roundi(enemy.max_hp/16.0)
						if dmg == 0:
							dmg = 1
						enemy.changeHP(-dmg)
						uiDescText.append(enemy.enemy_name + " took " + str(dmg) + " damage from being burned!")
						uiDescText.append(enemy.enemy_name + "'s attack is decreased!")

					elif enemy.is_in_group("Fire"):
						enemy.atk_stage_increase()
						
						enemy.effects[status] -= 1
						#heal 1/16
						var heal = roundi(enemy.max_hp/16.0)
						
						if heal == 0:
							heal = 1
						if enemy.current_hp + heal >= enemy.max_hp:
							heal = enemy.current_hp - enemy.max_hp
						enemy.changeHP(heal)
						uiDescText.append(enemy.enemy_name + "'s healed for " + str(heal) + " health from being burned!")
						uiDescText.append(enemy.enemy_name + "'s attack is increased!")

					else:
						uiDescText.append(enemy.enemy_name + " is unaffected from being burned!")
						enemy.status_multiplier = 1
						enemy.effects[status] -= 1
				elif status == "Soaked":
					if enemy.is_in_group("Fire") or enemy.is_in_group("Normal"):
						enemy.atk_stage_decrease()
						enemy.effects[status] -= 1
						var dmg = roundi(enemy.max_hp/16.0)
						uiDescText.append(enemy.enemy_name + " took " + str(dmg) + " damage from being soaked!")
						uiDescText.append(enemy.enemy_name + "'s attack is decreased!")

						enemy.changeHP(-dmg)
						
					elif enemy.is_in_group("Water"):
						enemy.atk_stage_increase()
						enemy.effects[status] -= 1
						#heal 1/16
						var heal = roundi(enemy.max_hp/16.0)
						
						if heal == 0:
							heal = 1
						if enemy.current_hp + heal >= enemy.max_hp:
							heal = enemy.current_hp - enemy.max_hp
						enemy.changeHP(heal)
						uiDescText.append(enemy.enemy_name + "'s healed for " + str(heal) + " health from being soaked!")
						uiDescText.append(enemy.enemy_name + "'s attack is increased!")

					else:
						uiDescText.append(enemy.enemy_name + " is unaffected from being soaked!")
						enemy.status_multiplier = 1
						enemy.effects[status] -= 1
				elif status == "Entangled":
					if enemy.is_in_group("Water") or enemy.is_in_group("Normal"):
						enemy.atk_stage_decrease()
						
						enemy.effects[status] -= 1
						var dmg = roundi(enemy.max_hp/16.0)
						uiDescText.append(enemy.enemy_name + " took " + str(dmg) + " damage from being entangled!")
						uiDescText.append(enemy.enemy_name + "'s attack is decreased!")
						enemy.changeHP(-dmg)

					elif enemy.is_in_group("Grass"):
						enemy.atk_stage_increase()
						
						enemy.effects[status] -= 1
						#heal 1/16
						var heal = roundi(enemy.max_hp/16.0)
						if heal == 0:
							heal = 1
						if enemy.current_hp + heal >= enemy.max_hp:
							heal = enemy.current_hp - enemy.max_hp
						enemy.changeHP(heal)
						uiDescText.append(enemy.enemy_name + "'s healed for " + str(heal) + " health from being entangled!")
						uiDescText.append(enemy.enemy_name + "'s attack is increased!")
						

					else:
						uiDescText.append(enemy.enemy_name + " is unaffected from being entangled!")
						enemy.status_multiplier = 1
						enemy.effects[status] -= 1
			elif enemy.effects[status] <= 0:
				enemy.status_multiplier = 1
		for i in enemyHPNode:
			i.updateHP()
			i.update_effects()
		if enemy.current_hp <= 0:
			print("true")
			battleMenu.gainExp(enemy,uiDescText)
			enemy_dead()
	if len(uiDescText) > 0:
		uiTextNode.get_node("DescText").typeText(uiDescText)
		await uiTextNode.get_node("DescText").done_typing
	if len(enemies) > 0:
		for enemy in enemies:
			if len(critters) == 0:
				return
			await get_tree().create_timer(.5).timeout
			enemy.action()
			await enemy.move_complete
			print("THANKS")
			for critter in partyHPNode:
				critter.update_effects()
			for i in enemyHPNode:
				i.update_effects()
			print("hi")
		battleMenu.startTurn()
	else:
		print("spawning new wave")
		battleMenu.fireTurn = false
		battleMenu.waterTurn = false
		battleMenu.grassTurn = false
		battleScene.spawnWave()
		battleMenu.get_node("WaveIntermissionUI").startIntermission()

func get_party_critters():
	return critters
	
	
func type_interaction(enemy_type, ally_type):
	if ally_type == "Grass":
		if enemy_type == "Water":
			return 0.5
		elif enemy_type == "Grass":
			return 1
		elif enemy_type == "Fire":
			return 2
	if ally_type == "Water":
		if enemy_type == "Water":
			return 1
		elif enemy_type == "Grass":
			return 2
		elif enemy_type == "Fire":
			return 0.5
	if ally_type == "Fire":
		if enemy_type == "Water":
			return 2
		elif enemy_type == "Grass":
			return 0.5
		elif enemy_type == "Fire":
			return 1
	if enemy_type == "Normal":
		return 1



func attack(critter,posx,posy):
	var tween = create_tween()
	tween.tween_property(critter, "position",Vector2(posx+-100,posy) ,0.1)
	tween.tween_property(critter, "position",Vector2(posx,posy) ,0.1)
	
	
	
	
	
func atkTime(time):
	wait_time = time
	
	
func _ready() -> void:
	wait_time = timer.wait_time
	
