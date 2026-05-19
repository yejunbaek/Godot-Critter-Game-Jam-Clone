extends Node2D

@onready var timer = get_node("Timer")
@onready var partyCritterUI = get_node("PartyCritterUI")
@onready var enemyCritterUI = get_node("EnemyCritterUI")
@onready var partyCritterMoveUI = get_node("PartyCritterMoveUI")
@onready var battleScene = get_parent()
@onready var partyNode = battleScene.get_node("Party")
@onready var enemyNode = battleScene.get_node("Enemies")
@onready var partyHPNode = battleScene.get_node("PartyHP")
@onready var enemyHPNode = battleScene.get_node("EnemyHP")
@onready var uiTextNode = battleScene.get_node("UIText")
@onready var partyMoves = get_node("PartyMoves")

@onready var pressActionCommand = preload("res://assets/press_action_command.tscn")

signal enemy_dead
signal effect_complete

var currCritter = ""
var currAttack = ""
var currItem = 0
var critterNode = null
var attackedEnemyNode = null
var fireTurn = true
var grassTurn = true
var waterTurn = true
var fireUp = true
var grassUp = true
var waterUp = true
var canInput = true
var inEnemyIndex = false

var waves 
var newWave = false
var inIntermission = false
var inspectingWave = false

var inGameOver = false

var uiDescText = []

# --- MOVE LAYOUT ---
# "move name": [[
#	 effects
# ], "type", "action command type", "who the moves targets", 
# "move description"]
# --- EFFECT TYPES ---
# ["damage", x, irrelevant]: deals x damage (turns are irrelevant)
# ["recoil", x, irrelevant]: recoils x damage (turns are irrelevant)
# ["attack", x, y]: changes attack by x for y turns
# ["defense", x, y]: changes defense by x for y turns
# ["heal", x, irrelevant]: heals x hp (turns are irrelevant)
# ["hp", x, y]: changes hp by x for y turns (can be used for dot)
# ["turn", irrelevant, irrelevant]: gives a turn (critter selected in function)
# --- ACTION COMMAND TYPES ---
# "none": no action command
# "press": click game with the moving bar entering green zone
# --- WHO THE MOVE TARGETS ---
# "self": targets who used it
# "party": targets a critter in the party
# "enemies": targets an enemy critter
var moves = {
	"Fireball": [[
		["damage", 2, 0]
		], "Fire", "press", "enemies", 
		"Deals small fire damamge to a single enemy"],
		
	"Burn Up": [[
		["defense", 1, 2]
		], "Fire", "none", "self", 
		"Raises this critter's defense"],
		
	"Flame Fuel": [[
		["attack", 3, 1]
		], "Fire", "none", "party",
		"Raises the attack of one of your critters"],
		
		
		
	"Uproot": [[
		["damage", 2, 0]
		], "Grass", "press", "enemies", 
		"Deals small grass damamge to a single enemy"],
		
	"Vine Wall": [[
		["defense", 1, 2]
		], "Grass", "none", "self", 
		"Raises this critter's defense"],
		
	"Life Dew": [[
		["heal", 5, 0]
		], "Grass", "none", "party",
		"Heals a chosen critter"],
		
		
		
	"Splash": [[
		["damage", 2, 0]
		], "Water", "press", "enemies", 
		"Deals small water damamge to a single enemy"],
		
	"Bubble Shield": [[
		["defense", 1, 2]
		], "Water", "none", "self", 
		"Raises this critter's defense"],
		
	#"Swift Current": [[
		#["turn", 0, 0]
		#], "Water", "none", "party", 
		#"Gives one of your critters an extra turn"],
		
	# new moves
	"Fire Tail" : [[
		["damage", 3, 0]
		], "Fire", "press", "enemies",
		"Deals fire damage to a single enemy and has a small chance to burn"],
		
	"Nature's Blade": [[
		["damage",3,0]
	], "Grass","press","enemies",
	"Deals grass damage to a single enemy and life steals when < 50% health"],
	
	"Scale Bash": [[
		["damage",3,0]
	], "Water","press","enemies",
	"Deals water damage to a single enemy and has a chance of stealing enemy defense"],
	
	"Nature's Shield": [[
		["defense",1,3]
	], "Water","none","self",
	"Has a chance of increasing defense based on enemy numbers"],
	
	"Kindle Kiss": [[
		["heal",1,0]
	], "Fire","none","self",
	"Healing for all allies for 3 turns"],
	"Bite": [[
		["damage",1,0]
	], "Normal","press","enemies",
	"Deals normal damage to a single enemy"],
	"Crunch": [[
		["damage",1,0]
	], "Normal","press","enemies",
	"Deals normal damage to a single enemy"],
	"Scratch": [[
		["damage",1,0]
	], "Normal","press","enemies",
	"Deals normal damage to a single enemy"],
	
	"Screech": [[
		["effect",0,0]
	], "Normal","none","enemies",
	"Reduces a chosen enemy's defense"],
	"Burn": [[
		["effect",0,0]
	], "Fire","none","enemies",
	"Burns a chosen enemy"],
	"Soak": [[
		["effect",0,0]
	], "Water","none","enemies",
	"Soaks a chosen enemy enemy"],
	"Entangle": [[
		["effect",0,0]
	], "Grass","none","enemies",
	"Entangles a chosen enemy"],
	"Howl": [[
		["effect",0,0]
	], "Normal","none","enemies",
	"Reduces a chosen enemy's attack"],
	"Blazing Erosion": [[
		["effect",0,0]
	], "Fire","none","enemies",
	"Reduces a chosen enemy's attack and a chance to burn"],
	"Thorn Pierce": [[
		["effect",0,0]
	], "Grass","none","enemies",
	"Reduces a chosen enemy's attack and a chance to entangle"],
	"Corrosive Spray": [[
		["effect",0,0]
	], "Water","none","enemies",
	"Reduces a chosen enemy's defense and a chance to soak"],
	"Mist Heal": [[
		["heal",1,0]
	], "Water","none","party",
	"Heals a single ally"],
	"Nature's Cure": [[
		["heal",1,0]
	], "Grass","none","party",
	"Cleanses an ally"],
	"Ocean's Grace": [[
		["heal",1,0]
	], "Water","none","party",
	"Cleanses an ally"],
	"Cleansing Ember": [[
		["heal",1,0]
	], "Fire","none","party",
	"Cleanses an ally"],
}

var items = {
	"Attack": 0,
	"Defense": 0,
	"HP": 0,
	
	"XP": 10,
	"Heal": 0,
	"Revive": 0
}



func _ready() -> void:
	partyCritterMoveUI.get_node("FireCritter").critter = partyNode.get_node("FireCritter")
	partyCritterMoveUI.get_node("GrassCritter").critter = partyNode.get_node("GrassCritter")
	partyCritterMoveUI.get_node("WaterCritter").critter = partyNode.get_node("WaterCritter")
	
	timer.timeout.connect(activateInput)
	
func useMove():
	if currCritter == "fire":
		fireTurn = false
		partyCritterUI.get_node("FireCritter").modulate.a = 0.5
	if currCritter == "grass":
		grassTurn = false
		partyCritterUI.get_node("GrassCritter").modulate.a = 0.5
	if currCritter == "water":
		waterTurn = false
		partyCritterUI.get_node("WaterCritter").modulate.a = 0.5
	
func activateInput():
	if not inEnemyIndex:
		canInput = true
	
func spawnActionCommand():
	var tween = create_tween().set_parallel()
	tween.tween_property(enemyCritterUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.tween_property(partyCritterMoveUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	get_node("Prompt").visible = false
	get_node("Prompt").text = "SELECT A CRITTER"
	tween.play()
	
	get_node("Timer").start(0.25)
		
	if currItem == 0:
		if moves[currAttack][2] == "press":
			var newActionCommand = pressActionCommand.instantiate()
			newActionCommand.position = Vector2(0, 250)
			add_child(newActionCommand)
		else:
			attack(false)
	else:
		if currItem == 1 or currItem == 2 or currItem == 3:
			var armourNames = ["Attack", "Defense", "HP"]
			
			items[armourNames[currItem-1]] -= 1
			if currItem == 1:
				attackedEnemyNode.base_attack += 15
			elif currItem == 2:
				attackedEnemyNode.base_defense += 15
			elif currItem == 3:
				attackedEnemyNode.base_hp += 15

			if attackedEnemyNode.currArmour != 0:
				items[armourNames[attackedEnemyNode.currArmour-1]] += 1
				
				if attackedEnemyNode.currArmour == 1:
					attackedEnemyNode.base_attack -= 15
				elif attackedEnemyNode.currArmour == 2:
					attackedEnemyNode.base_defense -= 15
				elif attackedEnemyNode.currArmour == 3:
					attackedEnemyNode.base_hp -= 15
				
			attackedEnemyNode.currArmour = currItem
			attackedEnemyNode.update_base_stats()
			
		elif currItem == 4:
			items["XP"] -= 1

			var exp = 20
			var max_exp = roundi(attackedEnemyNode.base_scaling * (attackedEnemyNode.level**1.2))
			
			if attackedEnemyNode.exp + exp >= max_exp:
				exp -= (max_exp - attackedEnemyNode.exp)
				attackedEnemyNode.level_up()
				
			while attackedEnemyNode.exp + exp >= max_exp:
				exp -= max_exp
				attackedEnemyNode.level_up()
				max_exp = roundi(attackedEnemyNode.base_scaling * (attackedEnemyNode.level**1.2))
				
			attackedEnemyNode.exp += exp
			attackedEnemyNode.max_exp = max_exp
			attackedEnemyNode.hpBar.updateHP()
			
			if not inIntermission:
				uiTextNode.get_node("DescText").typeText([attackedEnemyNode.critterName + " gained " + str(exp) + " experience!"])
				await uiTextNode.get_node("DescText").done_typing
				nextTurn()
				
		elif currItem == 5:
			items["Heal"] -= 1
			var oldHP = attackedEnemyNode.hp
			attackedEnemyNode.changeHP(20)
			attackedEnemyNode.hpBar.updateHP()
			var hpDiff = attackedEnemyNode.hp - oldHP
			attackedEnemyNode.effects["Burn"] = 0
			attackedEnemyNode.effects["Soaked"] = 0
			attackedEnemyNode.effects["Entangled"] = 0
			attackedEnemyNode.attack_stage = 0
			attackedEnemyNode.defense_stage = 0
			critterNode.hpBar.update_effects()
			if not inIntermission:
				if hpDiff > 0:
					uiTextNode.get_node("DescText").typeText([attackedEnemyNode.critterName + " healed " + str(hpDiff) + " health!"])
				else:
					uiTextNode.get_node("DescText").typeText([attackedEnemyNode.critterName + " is already at full health!"])

				await uiTextNode.get_node("DescText").done_typing
				nextTurn()
			
		elif currItem == 6:
			items["Revive"] -= 1
			reviveCritter(attackedEnemyNode)
			attackedEnemyNode.hpBar.visible = true
			attackedEnemyNode.hp = 0
			attackedEnemyNode.changeHP(attackedEnemyNode.maxHP/2)
			attackedEnemyNode.hpBar.updateHP()
			attackedEnemyNode.effects["Burn"] = 0
			attackedEnemyNode.effects["Soaked"] = 0
			attackedEnemyNode.effects["Entangled"] = 0
			attackedEnemyNode.attack_stage = 0
			attackedEnemyNode.defense_stage = 0
			critterNode.hpBar.update_effects()
			if attackedEnemyNode.critterType == "Fire":
				fireUp = true
			elif attackedEnemyNode.critterType == "Grass":
				grassUp = true
			elif attackedEnemyNode.critterType == "Water":
				waterUp = true
			
			if not inIntermission:
				uiTextNode.get_node("DescText").typeText([attackedEnemyNode.critterName + " has revived to half health!"])
				await uiTextNode.get_node("DescText").done_typing
				nextTurn()
			print("asdf")
			
		
func attack(crit):
	print("--------------------++++++++++++++++++++")
	await get_tree().create_timer(.5).timeout
	partyNode.get_node("Pointer").visible = false
	enemyNode.get_node("Pointer").visible = false
	get_node("Prompt").visible = false
	get_node("Prompt").text = "SELECT A CRITTER"
	uiDescText.clear()
	for effect in moves[currAttack][0]:
		if effect[0] == "damage":
			attack_anim(critterNode,critterNode.position.x,critterNode.position.y)
			await get_tree().create_timer(.5).timeout
			var baseAttack = partyMoves.atk_move(crit,currAttack,effect[1],moves[currAttack][1], critterNode,attackedEnemyNode)
			print("deals " + str(baseAttack) + " damage to " + attackedEnemyNode.enemy_name)
			
			if attackedEnemyNode != null:
				attackedEnemyNode.changeHP(-baseAttack)
				await attackedEnemyNode.Class.anim_done
				
				if attackedEnemyNode.enemy_name == "Thornusk":
					attackedEnemyNode.naturesshield(critterNode, uiDescText)
					
					for i in enemyHPNode.get_children():
						i.update_effects()
						
				if attackedEnemyNode.current_hp <= 0:
					uiDescText.append(attackedEnemyNode.enemy_name + " has been defeated!")
					
					if attackedEnemyNode.name == "Dullfin":
						attackedEnemyNode.oceansgift()
						
						if len(uiDescText) == 0:
							uiDescText.append("Nothing happened!")
					gainExp(attackedEnemyNode, uiDescText)
					
					battleScene.get_node("PartyHP").get_node("FireHP").updateHP()
					get_parent().get_node("PartyHP").get_node("GrassHP").updateHP()
					partyHPNode.get_node("WaterHP").updateHP()
					
					
					enemyNode.enemy_dead()
					
				for i in enemyHPNode.get_children():
					i.updateHP()
					
		if effect[0] == "attack":
			partyMoves.buff_move(currAttack, critterNode, attackedEnemyNode)
				
					
		if effect[0] == "defense":
			partyMoves.buff_move(currAttack,critterNode, attackedEnemyNode)
			
			
					
		if effect[0] == "heal":
			var heal = partyMoves.buff_move(currAttack, critterNode, attackedEnemyNode)
		
		if effect[0] == "effect":
			partyMoves.effect_move(currAttack,critterNode, attackedEnemyNode)
		
		critterNode.hpBar.update_effects()

		#if effect[0] == "turn":
			#if attackedEnemyNode.critterType == "Fire":
				#partyCritterUI.get_node("FireCritter").modulate.a = 1
				#fireTurn = true
			#if attackedEnemyNode.critterType == "Grass":
				#partyCritterUI.get_node("GrassCritter").modulate.a = 1
				#grassTurn = true
			#if attackedEnemyNode.critterType == "Water":
				#partyCritterUI.get_node("WaterCritter").modulate.a = 1
				#waterTurn = true
	
	if not newWave:
		uiTextNode.get_node("DescText").typeText(uiDescText)
		await uiTextNode.get_node("DescText").done_typing
		print("hio")
		emit_signal("enemy_dead")
		nextTurn()
		
func nextTurn():
	print("nextTurnnextTurnnextTurn")
	if (fireTurn or grassTurn or waterTurn):
		print(fireTurn, grassTurn, waterTurn)
		print("MOVING UI")
		get_node("Prompt").visible = true

		var tween = create_tween().set_parallel()
		tween.tween_property(partyCritterUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.play()
	else:
		if not newWave:
			get_node("Prompt").visible = false
			enemyNode.enemy_turn()
	newWave = false
		
func startTurn():
	await get_tree().create_timer(.5).timeout
	print("START")
	fireTurn = fireUp
	grassTurn = grassUp
	waterTurn = waterUp
	uiDescText = []
	
	print("upupupupupupupupupup")
	print(fireUp)
	print(grassUp)
	print(waterUp)
	
	var healer
	for critter in enemyNode.critters:
		if critter.healing_stage > 0:
			healer = critter
	if healer != null:
		var hpBar
		for critter in enemyNode.critters:
			var heal_amount = roundi(critter.maxHP/8)
			print(heal_amount, " healing")
			if heal_amount == 0:
				heal_amount = 1
			if critter.hp + heal_amount >= critter.maxHP:
				heal_amount = critter.maxHP - critter.hp
			critter.changeHP(heal_amount)
			if heal_amount > 0:
				uiDescText.append(critter.critterName + " health healed for "+ str(heal_amount) +"!")
			else:
				uiDescText.append(critter.critterName + " is already at full health!")
			if critter.critterType == "Fire":
				hpBar = partyHPNode.get_node("FireHP")
			if critter.critterType == "Grass":
				hpBar = partyHPNode.get_node("GrassHP")
			if critter.critterType == "Water":
				hpBar = partyHPNode.get_node("WaterHP")
			hpBar.critter = critter
			hpBar.updateHP()
		uiTextNode.get_node("DescText").typeText(uiDescText)
		await uiTextNode.get_node("DescText").done_typing
		healer.healing_stage -= 1
		
	await get_tree().create_timer(0.5).timeout
		
	uiDescText.clear()
	if fireTurn:
		partyCritterUI.get_node("FireCritter").modulate.a = 1
		partyCritterUI.get_node("FireCritter").visible = true
		partyNode.get_node("FireCritter").activateEffects()
	
	if grassTurn:
		partyCritterUI.get_node("GrassCritter").modulate.a = 1
		partyCritterUI.get_node("GrassCritter").visible = true
		partyNode.get_node("GrassCritter").activateEffects()
		
	if waterTurn:
		partyCritterUI.get_node("WaterCritter").modulate.a = 1
		partyCritterUI.get_node("WaterCritter").visible = true
		partyNode.get_node("WaterCritter").activateEffects()
	
	if len(uiDescText) > 0:
		print(true, " WEFWEF")
		uiTextNode.get_node("DescText").typeText(uiDescText)
		await uiTextNode.get_node("DescText").done_typing
	

	
	for i in partyHPNode.get_children():
		i.update_effects()
	
	nextTurn()

func type_interaction(ally_type, enemy_type):
	if enemy_type == "Grass":
		if ally_type == "Water":
			return 0.5
		elif ally_type == "Grass":
			return 1
		elif ally_type == "Fire":
			return 2
	if enemy_type == "Water":
		if ally_type == "Water":
			return 1
		elif ally_type == "Grass":
			return 2
		elif ally_type == "Fire":
			return 0.5
	if enemy_type == "Fire":
		if ally_type == "Water":
			return 2
		elif ally_type == "Grass":
			return 0.5
		elif ally_type == "Fire":
			return 1
	if ally_type == "Normal":
		return 1
	if enemy_type == "Normal":
		return 1

func addItem(itemType):
	items[itemType] += 1

func downCritter(critterType):
	if critterType == "Fire":
		fireUp = false
		partyCritterUI.get_node("FireCritter").visible = false
		partyCritterMoveUI.get_node("FireCritter").visible = false
	if critterType == "Grass":
		grassUp = false
		partyCritterUI.get_node("GrassCritter").visible = false
		partyCritterMoveUI.get_node("GrassCritter").visible = false
	if critterType == "Water":
		waterUp = false
		partyCritterUI.get_node("WaterCritter").visible = false
		partyCritterMoveUI.get_node("WaterCritter").visible = false

func reviveCritter(revvedCritter):
	revvedCritter.visible = true
	enemyNode.critters.append(revvedCritter)
	if revvedCritter.critterType == "Fire":
		fireUp = true
		partyCritterUI.get_node("FireCritter").visible = true
		partyCritterMoveUI.get_node("FireCritter").visible = true
	if revvedCritter.critterType == "Grass":
		grassUp = true
		partyCritterUI.get_node("GrassCritter").visible = true
		partyCritterMoveUI.get_node("GrassCritter").visible = true
	if revvedCritter.critterType == "Water":
		waterUp = true
		partyCritterUI.get_node("WaterCritter").visible = true
		partyCritterMoveUI.get_node("WaterCritter").visible = true

func attack_anim(critter,posx,posy):
	var tween = create_tween()
	tween.tween_property(critter, "position",Vector2(posx+100,posy) ,0.1)
	tween.tween_property(critter, "position",Vector2(posx,posy) ,0.1)

func gainExp(enemy, descText):
	var exp_gain = enemy.base_exp * (enemy.level)**1.2
	var level_up = false
	var critters = enemyNode.critters
	var exp = roundi(exp_gain / len(critters))
	descText.append("Party members gain " + str(exp) + " experience!")
	for critter in critters:
		exp = roundi(exp_gain / len(critters))
		var max_exp = roundi(critter.base_scaling * (critter.level**1.2))
		if critter.exp + exp >= max_exp:
			level_up = true
			exp -= (max_exp - critter.exp)
			critter.level_up()

		while critter.exp + exp >= max_exp:
			exp -= max_exp
			critter.level_up()

			max_exp = roundi(critter.base_scaling * (critter.level**1.2))
		if level_up:
			descText.append(critter.critterName + " leveled up to level " + str(critter.level) + "! All stats are increased!")
		critter.exp += exp
		critter.max_exp = max_exp
		print(critter.level)
		print(exp, " ", critter.critterName, " exp ", critter.max_exp)
		
		critter.hpBar.updateHP()
