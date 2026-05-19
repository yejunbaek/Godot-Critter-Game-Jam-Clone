extends Node2D

@onready var partyCritters = [
	preload("res://party critters/party_fox.tscn"),
	preload("res://party critters/party_crab.tscn"),
	preload("res://party critters/party_fish.tscn")
]

# [enemy node, size for hp bar, position in hp bar(null if no change)]
@onready var enemyNodes = {
	"Thornusk": [preload("res://Enemy/Thornusk.tscn"), Vector2(2, 2), null],
	"Scarfin": [preload("res://Enemy/Scarfin.tscn"), Vector2(2, 2), null],
	"Ignarak": [preload("res://Enemy/Ignarak.tscn"), Vector2(1.75, 1.924), null],
	"Fleethorn": [preload("res://Enemy/Fleethorn.tscn"), Vector2(2.3,2.3), null],
	"Volcarden": [preload("res://Enemy/Volcarden.tscn"), Vector2(2,2),null],
	"Serenox": [preload("res://Enemy/Serenox.tscn"),Vector2(2,2),null],
	"Torrentide": [preload("res://Enemy/Torrentide.tscn"), Vector2(2,2),null],
	"Mystiwisp": [preload("res://Enemy/Mystiwisp.tscn"), Vector2(1,1),null],
	"Dullfin": [preload("res://Enemy/Dullfin.tscn"), Vector2(2,2),null],
	"Nullvyrn": [preload("res://Enemy/Nullvyrn.tscn"), Vector2(0.6, 0.6), null]
}

var basicEnemyNames = [
	"Thornusk",
	"Scarfin",
	"Ignarak",
	"Fleethorn",
	"Volcarden",
	"Serenox",
	"Torrentide",
	"Mystiwisp",
	"Dullfin",
]

@onready var enemyBattleSide = get_node("Enemies")
@onready var attacker = get_node("Enemies/Attacker")
@onready var tanker = get_node("Enemies/Tanker")
@onready var healer = get_node("Enemies/Healer")
@onready var boss = get_node("Enemies/Boss")
@onready var battleBG = get_node("BattleBackground")
@onready var bossBG = get_node("BossBackground")
@onready var bossTransition = get_node("Transitions")

@onready var bossTimer: Timer = $bossTimer
@onready var camera: Camera2D = $Camera


@onready var partyNode = get_node("Party")
@onready var enemyNode = get_node("Enemies")
@onready var partyHPNode = get_node("PartyHP")
@onready var enemyHPNode = get_node("EnemyHP")
@onready var battleMenu = get_node("BattleMenu")
@onready var inventory = get_node("Party")
@onready var enemyCritterUI = battleMenu.get_node("EnemyCritterUI")
@onready var partyCritterSelectUI = battleMenu.get_node("PartyCritterUI")
@onready var partyCritterMoveUI = battleMenu.get_node("PartyCritterMoveUI")
@onready var partyCritterNodes = [
	partyNode.get_node("FireCritter"),
	partyNode.get_node("GrassCritter"),
	partyNode.get_node("WaterCritter")
]
@onready var enemyClassNodes = [
	enemyNode.get_node("Attacker"),
	enemyNode.get_node("Tanker"),
	enemyNode.get_node("Healer"),
	enemyNode.get_node("Boss")
]
@onready var partyHPBars = [
	partyHPNode.get_node("FireHP"),
	partyHPNode.get_node("GrassHP"),
	partyHPNode.get_node("WaterHP")
]
@onready var enemyHPBars = [
	enemyHPNode.get_node("EnemyHPBar"),
	enemyHPNode.get_node("EnemyHPBar2"),
	enemyHPNode.get_node("EnemyHPBar3")
]
@onready var partySelectButtons = [
	partyCritterSelectUI.get_node("FireCritter"),
	partyCritterSelectUI.get_node("GrassCritter"),
	partyCritterSelectUI.get_node("WaterCritter")
]
@onready var partyMoveButtons = [
	partyCritterMoveUI.get_node("FireCritter"),
	partyCritterMoveUI.get_node("GrassCritter"),
	partyCritterMoveUI.get_node("WaterCritter")
]
@onready var enemySelectButtons = [
	enemyCritterUI.get_node("Enemy1"),
	enemyCritterUI.get_node("Enemy2"),
	enemyCritterUI.get_node("Enemy3")
]

var waves = [
	["Thornusk", "",""],
	["Dullfin", "Volcarden", "Fleethorn"],
	["Dullfin", "Volcarden", "Fleethorn"],
	["Dullfin", "Volcarden", "Fleethorn"],
	["Dullfin", "Volcarden", "Fleethorn"],
	["Dullfin", "Volcarden", "Fleethorn"],
	["Dullfin", "Volcarden", "Fleethorn"],
	["Dullfin", "Volcarden", "Fleethorn"],
	["", "Nullvyrn", ""]
]

var waveNum = 0

var boss_round = false
signal bossRound

func _ready() -> void:
	boss_round = false
	for i in 3:
		var newHPCritter = partyCritters[i].instantiate()
		newHPCritter.position = Vector2(-141.333, -14.667)
		newHPCritter.isUICritter = true
		partyHPBars[i].add_child(newHPCritter)
		
		var newSelectCritter = partyCritters[i].instantiate()
		newSelectCritter.position = Vector2(75, 75)
		newSelectCritter.isUICritter = true
		partySelectButtons[i].add_child(newSelectCritter)
		
		var newMoveCritter = partyCritters[i].instantiate()
		newMoveCritter.position = Vector2(75, 75)
		newMoveCritter.isUICritter = true
		partyMoveButtons[i].add_child(newMoveCritter)

func spawnWave():
	battleMenu.newWave = true
	
	if waveNum%10 == 0:
		waves.append(["","Nullvyrn",""])
	else:
		waves.append([
			basicEnemyNames.pick_random(),
			basicEnemyNames.pick_random(),
			basicEnemyNames.pick_random()
		])
	
	if waveNum < waves.size():
		var enemiesToSpawn = waves[waveNum]
		inventory.income(waveNum)
		waveNum += 1
		for i in 3:
			if enemyNodes.get(enemiesToSpawn[i]):
				
				var newEnemy = enemyNodes.get(enemiesToSpawn[i])[0].instantiate()
				newEnemy.position = Vector2(0, -150 + (150 * i))
				enemyHPBars[i].enemy = newEnemy
				enemySelectButtons[i].enemy = newEnemy
				newEnemy.hpBar = enemyHPBars[i]
				battleBG.visible = true
				bossBG.visible = false
				boss_round = false
				if newEnemy.is_in_group("Attacker"):
					attacker.add_child(newEnemy)
				elif newEnemy.is_in_group("Tanker"):
					tanker.add_child(newEnemy)
				elif newEnemy.is_in_group("Healer"):
					healer.add_child(newEnemy)
				elif newEnemy.is_in_group("Boss"):
					boss_round = true
					await battleMenu.get_node("WaveIntermissionUI").get_node("MainMenu").get_node("NextWave").complete
					bossTransition.set_next_animation(true)
					await get_tree().create_timer(1).timeout
					battleBG.visible = false
					bossBG.visible = true
					bossTransition.set_next_animation(false)
					boss.add_child(newEnemy)
					await get_tree().create_timer(1).timeout
					
				newEnemy.set_stats(waveNum)
				enemyBattleSide.enemies.append(newEnemy)
				newEnemy.spawned()
				var newHPEnemy = enemyNodes.get(enemiesToSpawn[i])[0].instantiate()
				newHPEnemy.scale = enemyNodes.get(enemiesToSpawn[i])[1]
				
				if enemyNodes.get(enemiesToSpawn[i])[2] == null:
					newHPEnemy.position = Vector2(141.333, -14.667)
				else:
					newHPEnemy.position = enemyNodes.get(enemiesToSpawn[i])[2]
				
				for barNode in enemyHPBars[i].get_children():
					if not barNode.is_in_group("UINode"):
						barNode.queue_free()
					if barNode.name == "InfoButton":
						barNode.visible = true
				for buttonNode in enemySelectButtons[i].get_children():
					if not buttonNode.is_in_group("UINode"):
						buttonNode.queue_free()
				if newEnemy.is_in_group("Fire"):
					enemyHPBars[i].show_type("Fire")
				elif newEnemy.is_in_group("Water"):
					enemyHPBars[i].show_type("Water")
				elif newEnemy.is_in_group("Grass"):
					enemyHPBars[i].show_type("Grass")
				elif newEnemy.is_in_group("Normal"):
					enemyHPBars[i].show_type("Normal")
				enemyHPBars[i].update_effects()
				enemyHPBars[i].add_child(newHPEnemy)
				enemyHPBars[i].updateHP()
				enemyHPBars[i].visible = true
				
				var newSelectEnemy = enemyNodes.get(enemiesToSpawn[i])[0].instantiate()
				newSelectEnemy.scale = enemyNodes.get(enemiesToSpawn[i])[1]
				newSelectEnemy.position = Vector2(75, 75)
				enemySelectButtons[i].add_child(newSelectEnemy)
				
				enemyBattleSide.alive_enemies += 1
			else:
				enemyHPBars[i].visible = false
				enemySelectButtons[i].enemy = null
		
		if waveNum == 1:
			print("startstartstart")
			battleMenu.startTurn()
			get_node("NewWaveUI").showUI()

func startGame():
	partyNode.gold = 0
	enemyBattleSide.critters = []
	battleBG.visible = true
	for currClassNode in enemyClassNodes:
		for currEnemy in currClassNode.get_children():
			currEnemy.queue_free()
			
	for currPartyCritter in partyCritterNodes:
		currPartyCritter.level = 0
		currPartyCritter.level_up()
		
		currPartyCritter.hp = currPartyCritter.maxHP
		currPartyCritter.visible = true
		enemyBattleSide.critters.append(currPartyCritter)
		
		if currPartyCritter.critterType == "Fire":
			currPartyCritter.moves = [
				"Crunch",
				"Howl",
				"",
				""
			]
		elif currPartyCritter.critterType == "Grass":
			currPartyCritter.moves = [
				"Scratch",
				"Screech",
				"",
				""
			]
		elif currPartyCritter.critterType == "Water":
			currPartyCritter.moves = [
				"Bite",
				"",
				"",
				""
			]
			
		currPartyCritter.effects["Burned"] = 0
		currPartyCritter.effects["Entangled"] = 0
		currPartyCritter.effects["Soaked"] = 0
		currPartyCritter.attack_stage = 0
		currPartyCritter.attack_stage_rounds = 0
		currPartyCritter.defense_stage = 0
		currPartyCritter.defense_stage_rounds = 0
		currPartyCritter.healing_stage = 0
	for currHPBar in partyHPBars:
		currHPBar.visible = true
		currHPBar.updateHP()
		currHPBar.update_effects()
		currHPBar.show_type()
		
	battleMenu.fireUp = true
	battleMenu.grassUp = true
	battleMenu.waterUp = true
	
	enemyBattleSide.enemies = []
	enemyBattleSide.alive_enemies = 0
	
	battleMenu.items["Attack"] = 0
	battleMenu.items["Defense"] = 0
	battleMenu.items["HP"] = 0
	battleMenu.items["XP"] = 0
	battleMenu.items["Heal"] = 3
	battleMenu.items["Revive"] = 1
	
	battleMenu.inGameOver = false
	
	waves = [
		["","Thornusk",""],
		["Fleethorn","Thornusk",""],
		["Scarfin","Dullfin",""],
		["Serenox","Ignarak","Volcarden"],
		["Scarfin","Fleethorn","Ignarak"],
		["Volcarden","Torrentide","Dullfin"],
		["Scarfin","Torrentide","Serenox"],
		["Torrentide","Fleethorn","Mystiwisp"],
		["Mystiwisp","Volcarden","Mystiwisp"],
	]
	
	waveNum = 0
	spawnWave()
