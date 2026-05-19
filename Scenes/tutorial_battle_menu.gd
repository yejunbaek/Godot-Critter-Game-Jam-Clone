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

@onready var tutorial: Node2D = $".."
signal complete
signal turn_complete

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
		"Raises this critter's defense by 1 stage for 3 turns"],
		
	"Flame Fuel": [[
		["attack", 3, 1]
		], "Fire", "none", "party",
		"Raises the attack of one of your critters by 1 stage for 3 turns"],
		
		
		
	"Uproot": [[
		["damage", 2, 0]
		], "Grass", "press", "enemies", 
		"Deals small grass damamge to a single enemy"],
		
	"Vine Wall": [[
		["defense", 1, 2]
		], "Grass", "none", "self", 
		"Raises this critter's defense by 1 stage for 3 turns"],
		
	"Life Dew": [[
		["heal", 5, 0]
		], "Grass", "none", "party",
		"Heals a chosen critter"],
		
		
		
	"Splash": [[
		["damage", 2, 0]
		], "Water", "press", "enemies", 
		"Deals small grass damamge to a single enemy"],
		
	"Bubble Shield": [[
		["defense", 1, 2]
		], "Water", "none", "self", 
		"Raises this critter's defense by 1 stage for 3 turns"],
		
	"Swift Current": [[
		["turn", 0, 0]
		], "Water", "none", "party", 
		"Gives one of your critters an extra turn"],
		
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
		["damage",2,0]
	], "Water","press","enemies",
	"Deals water damage to a single enemy and has a chance of stealing enemy defense"],
	
	"Nature's Shield": [[
		["defense",1,3]
	], "Water","none","self",
	"Has a chance of increasing defense based on enemy numbers"],
	
	"Kindle Kiss": [[
		["heal",1,0]
	], "Grass","none","self",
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
	"Deals normal damage to a single enemy"]
		
}

var items = {
	"Attack": 0,
	"Defense": 0,
	"HP": 0,
	
	"XP": 0,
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

			var exp = 10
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
				uiTextNode.get_node("DescText").typeText([attackedEnemyNode.critterName + " gained " + str(exp) + " XP!"])
				await uiTextNode.get_node("DescText").done_typing
				nextTurn()
				
		elif currItem == 5:
			items["Heal"] -= 1
			var oldHP = attackedEnemyNode.hp
			attackedEnemyNode.changeHP(20)
			attackedEnemyNode.hpBar.updateHP()
			var hpDiff = attackedEnemyNode.hp - oldHP
			
			if not inIntermission:
				if hpDiff > 0:
					uiTextNode.get_node("DescText").typeText([attackedEnemyNode.critterName + " healed " + str(hpDiff) + " HP!"])
				else:
					uiTextNode.get_node("DescText").typeText([attackedEnemyNode.critterName + " stands unchanged..."])

				await uiTextNode.get_node("DescText").done_typing
				nextTurn()
			
		elif currItem == 6:
			items["Revive"] -= 1
			reviveCritter(attackedEnemyNode)
			attackedEnemyNode.hpBar.visible = true
			attackedEnemyNode.hp = 0
			attackedEnemyNode.changeHP(attackedEnemyNode.maxHP/2)
			attackedEnemyNode.hpBar.updateHP()
			
			if attackedEnemyNode.critterType == "Fire":
				fireUp = true
			elif attackedEnemyNode.critterType == "Grass":
				grassUp = true
			elif attackedEnemyNode.critterType == "Water":
				waterUp = true
			
			if not inIntermission:
				uiTextNode.get_node("DescText").typeText([attackedEnemyNode.critterName + " has revived!"])
				await uiTextNode.get_node("DescText").done_typing
				nextTurn()
			print("asdf")
		
func attack(crit):
	print("--------------------++++++++++++++++++++")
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
				
				if attackedEnemyNode.current_hp <= 0:
					if attackedEnemyNode.enemy_name == "Thornusk":
						attackedEnemyNode.naturesshield()
						uiDescText.append(attackedEnemyNode.enemy_name + "'s defense is increased!")
						uiTextNode.get_node("DescText").typeText(uiDescText)
						for i in enemyHPNode.get_children():
							i.update_effects()
					
					if attackedEnemyNode.name == "Dullfin":
						attackedEnemyNode.oceansgift()
						
					var exp_gain = attackedEnemyNode.base_exp * (attackedEnemyNode.level)**1.1
					var critters = enemyNode.critters
					for critter in critters:
						var exp = roundi(exp_gain / len(critters))
						var max_exp = roundi(critter.base_scaling * (critter.level**1.2))
						if critter.exp + exp >= max_exp:
							exp -= (max_exp - critter.exp)
							critter.level_up()
						while critter.exp + exp >= max_exp:
							exp -= max_exp
							critter.level_up()
							max_exp = roundi(critter.base_scaling * (critter.level**1.2))

						critter.exp += exp
						critter.max_exp = max_exp
						print(critter.level)
						print(exp, " ", critter.name, " exp ", critter.max_exp)
						
						
						critter.hpBar.updateHP()
						
						print(max_exp)
					
					battleScene.get_node("PartyHP").get_node("FireHP").updateHP()
					get_parent().get_node("PartyHP").get_node("GrassHP").updateHP()
					partyHPNode.get_node("WaterHP").updateHP()
					
					
					enemyNode.enemy_dead()
					
				for i in enemyHPNode.get_children():
					i.updateHP()
					
		if effect[0] == "attack":
			partyMoves.buff_move(currAttack, attackedEnemyNode)
				
					
		if effect[0] == "defense":
			partyMoves.buff_move(currAttack, attackedEnemyNode)
			
			
					
		if effect[0] == "heal":
			var heal = partyMoves.buff_move(currAttack, attackedEnemyNode)
		
		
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
		if tutorial.tutorial:
			emit_signal("complete")
		if tutorial.critter_moves:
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
			if tutorial.tutorial:
				emit_signal("turn_complete")
			else:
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
			var heal_amount = roundi(critter.maxHP/10.0)
			print(heal_amount, " healing")
			if heal_amount == 0:
				heal_amount = 1
			if critter.hp + heal_amount >= critter.maxHP:
				heal_amount = critter.maxHP - critter.hp
			critter.changeHP(heal_amount)
			if heal_amount > 0:
				uiDescText.append(critter.name + " health healed for "+ str(heal_amount) +"!")
				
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
	var critter
	if critterType == "Fire":
		fireUp = true
		critter = partyNode.get_node("FireCritter")
		reviveCritter(critter)
		partyCritterUI.get_node("FireCritter").visible = true
		partyCritterMoveUI.get_node("FireCritter").visible = true
	if critterType == "Grass":
		grassUp = true
		critter = partyNode.get_node("GrassCritter")
		reviveCritter(critter)
		partyCritterUI.get_node("GrassCritter").visible = true
		partyCritterMoveUI.get_node("GrassCritter").visible = true
	if critterType == "Water":
		waterUp = true
		critter = partyNode.get_node("WaterCritter")
		reviveCritter(critter)
		partyCritterUI.get_node("WaterCritter").visible = true
		partyCritterMoveUI.get_node("WaterCritter").visible = true
	critter.hpBar.visible = true
	critter.hp = 0
	critter.changeHP(critter.maxHP)
	critter.hpBar.updateHP()
	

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
