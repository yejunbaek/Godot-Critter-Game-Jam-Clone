extends Node2D


@onready var partyCritters = [
	preload("res://party critters/party_foxTutorial.tscn"),
	preload("res://party critters/party_crabTutorial.tscn"),
	preload("res://party critters/party_fishTutorial.tscn")
]

# [enemy node, size for hp bar, position in hp bar(null if no change)]
@onready var enemyNodes = {
	"Thornusk": [preload("res://Enemy/ThornuskTutorial.tscn"), Vector2(2, 2), null],
	"Scarfin": [preload("res://Enemy/ScarfinTutorial.tscn"), Vector2(2, 2), null],
	"Ignarak": [preload("res://Enemy/IgnarakTutorial.tscn"), Vector2(1.75, 1.924), null],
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
	["Thornusk", "Ignarak", "Scarfin"],
]

var waveNum = 0

@onready var pointer1 = get_node("Pointer")
@onready var pointer2 = get_node("Pointer2")
@onready var pointer3 = get_node("Pointer3")

@onready var pointer4 = get_node("Pointer4")
@onready var pointer5 = get_node("Pointer5")
@onready var pointer6 = get_node("Pointer6")
@onready var hpPointer = get_node("HPpointer")
@onready var exp_pointer: Node2D = $"Exp Pointer"
@onready var level_pointer: Node2D = $"Level pointer"
@onready var effect_pointer: Node2D = $"effect pointer"
@onready var enemies: Node2D = $Enemies

@onready var fire_critter: TextureButton = $BattleMenu/PartyCritterUI/FireCritter
@onready var grass_critter: TextureButton = $BattleMenu/PartyCritterUI/GrassCritter
@onready var water_critter: TextureButton = $BattleMenu/PartyCritterUI/WaterCritter
@onready var moves: Button = $BattleMenu/ActionUI/Moves


@onready var enemy_1: TextureButton = $BattleMenu/EnemyCritterUI/Enemy1
@onready var moves_pointer: Sprite2D = $MovesPointer
@onready var move_1: Button = $BattleMenu/MoveUI/Move1

@onready var crunch_pointer: Sprite2D = $"Bite Pointer"
@onready var enemy_pointer: Sprite2D = $EnemyPointer
@onready var action_command_sprite: Node2D = $actionCommandSprite
@onready var fire_critter_move: TextureButton = $BattleMenu/PartyCritterMoveUI/FireCritter
@onready var enemy_hp_bar_3: Node2D = $EnemyHP/EnemyHPBar3
@onready var enemy_hp_bar_2: Node2D = $EnemyHP/EnemyHPBar2
@onready var enemy_hp_bar: Node2D = $EnemyHP/EnemyHPBar
@onready var item_pointer: Sprite2D = $ItemPointer


@onready var uiTutTextNode = get_node("TutorialText")
@onready var uiTextNode: Node2D = $UIText

@onready var enemy_2: TextureButton = $BattleMenu/EnemyCritterUI/Enemy2
@onready var enemy_3: TextureButton = $BattleMenu/EnemyCritterUI/Enemy3

@onready var items: Button = $BattleMenu/ActionUI/Items
@onready var skip: Button = $BattleMenu/ActionUI/Skip
@onready var back1: Button = $BattleMenu/ActionUI/Back
@onready var back2: Button = $BattleMenu/EnemyCritterUI/Back
@onready var grass_critter1: TextureButton = $BattleMenu/PartyCritterMoveUI/GrassCritter
@onready var water_critter1: TextureButton = $BattleMenu/PartyCritterMoveUI/WaterCritter
@onready var back3: Button = $BattleMenu/PartyCritterMoveUI/Back
@onready var back4: Button = $BattleMenu/MoveUI/Back

@onready var burnoff: Sprite2D = $effects/Burn2
@onready var wateroff: Sprite2D = $effects/Waterdrop2
@onready var vineoff: Sprite2D = $effects/Vine2
@onready var swordoff: Sprite2D = $effects/Sword3
@onready var shieldoff: Sprite2D = $effects/Shield2
@onready var sword_broken: Sprite2D = $effects/SwordBroken
@onready var shield_broken: Sprite2D = $effects/ShieldBroken
@onready var burn: Sprite2D = $effects/Burn
@onready var waterdrop: Sprite2D = $effects/Waterdrop
@onready var vine: Sprite2D = $effects/Vine
@onready var sword: Sprite2D = $effects/Sword
@onready var shield: Sprite2D = $effects/Shield
@onready var enemy_index_pointer: Node2D = $EnemyIndexPointer
@onready var xp: TextureButton = $BattleMenu/ItemUI/XP
@onready var revive: TextureButton = $BattleMenu/ItemUI/Revive
@onready var heal: TextureButton = $BattleMenu/ItemUI/Heal
@onready var type_pointer: Node2D = $TypePointer
@onready var class_pointer: Node2D = $classpointer
@onready var classes: Node2D = $Classes



@onready var type: Node2D = $type


var tutorial = true
var critter_moves = false

signal complete



@onready var fire_pointer: Sprite2D = $FirePointer



func _ready() -> void:
	playTutorial()

func playTutorial():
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
	enemy_index_pointer.visible = false
	critter_moves = false
	move_1.disabled = true
	uiTextNode.visible = false
	uiTutTextNode.visible = true
	battleMenu.visible = false
	pointer1.visible = false
	pointer2.visible = false
	pointer3.visible = false
	pointer4.visible = false
	pointer5.visible = false
	pointer6.visible = false
	hpPointer.visible = false
	exp_pointer.visible = false
	level_pointer.visible = false
	effect_pointer.visible = false
	moves_pointer.visible = false
	crunch_pointer.visible = false
	enemy_pointer.visible = false
	action_command_sprite.visible = false
	water_critter.disabled = true
	fire_critter.disabled = true
	moves.disabled = true
	enemy_1.disabled = true
	enemy_2.disabled = true
	enemy_3.disabled = true
	items.disabled = true
	skip.disabled = true
	back1.disabled = true
	back2.disabled = true
	grass_critter1.disabled = true
	water_critter1.disabled = true
	back3.disabled = true
	back4.disabled = true
	grass_critter.disabled = true
	water_critter.disabled = true
	burnoff.visible = false
	wateroff.visible = false
	vineoff.visible = false
	swordoff.visible = false
	shieldoff.visible = false
	sword_broken.visible = false
	shield_broken.visible = false
	burn.visible = false
	waterdrop.visible = false
	vine.visible = false
	sword.visible = false
	shield.visible = false
	enemy_hp_bar.get_node("InfoButton").disabled = true
	enemy_hp_bar_2.get_node("InfoButton").disabled = true
	enemy_hp_bar_3.get_node("InfoButton").disabled = true
	item_pointer.visible = false
	moves.disabled = false
	class_pointer.visible = false
	type_pointer.visible = false
	classes.visible = false
	type.visible = false
	
	var enemyHPUI = get_node("EnemyHP")
	enemyHPUI.visible = false
	var partyHPUI = get_node("PartyHP")
	partyHPUI.visible = false
	var party = get_node("Party")
	party.visible = false
		
	var uiDescText = []
	uiDescText.append("Welcome to Critter Crisis! This is a game of strategy and whole lot of battles!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	
	uiDescText.clear()
	uiDescText.append("To get started, let's take a look at your critters!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	party.visible = true
	uiDescText.append("These critters will be a part of your party for the entire game!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	pointer1.visible = true
	uiDescText.append("This is your first critter: a fire type fox: Pyrix!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	pointer1.visible = false
	pointer2.visible = true
	uiDescText.append("This is your second critter: a grass type beetle: Spriggle!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	pointer2.visible = false
	pointer3.visible = true
	uiDescText.append("This is your third and last critter: a water type fish: Coralyn!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	pointer3.visible = false
	uiDescText.append("Now it's time to introduce you to your enemies!")
	uiDescText.append("Let's spawn them in now, shall we? (Click the screen)")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	spawnWave()
	uiDescText.clear()
	uiDescText.append("Great! Now, let's see what we have here.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	pointer4.visible = true
	uiDescText.clear()
	uiDescText.append("This one is a tank, meaning it'll take a lot more hits to take it down.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	pointer4.visible = false
	pointer5.visible = true
	uiDescText.append("This one specializes in dealing damage but takes a lot less hits to take down.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	pointer5.visible = false
	pointer6.visible = true
	uiDescText.append("This one also specializes in dealing damage, but it also has a special passive ability!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	pointer6.visible = false
	uiDescText.append("Now that we've seen the critters, let's get to fighting!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	type.visible = true
	enemyHPUI.visible = true
	partyHPUI.visible = true
	uiDescText.append("Before we start, let's quickly go over what we're looking at.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	
	enemy_index_pointer.visible = true
	uiDescText.append("You can inspect an enemy and it's stats by clicking on the magnifying glass!")
	uiDescText.append("They will tell you all you'll need to know about the enemy!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	enemy_index_pointer.visible = false
	hpPointer.visible = true
	uiDescText.append("These are the health points for each critter. A critter will be defeated once its HP hits 0.")
	uiDescText.append("Don't worry about your critters, though. You can bring them back by using a revive item!")
	uiDescText.append("Items can be purchased in between waves in a shop, along with armours and moves!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	hpPointer.visible = false
	exp_pointer.visible = true
	uiDescText.append("The bars below your critter's HP bars are EXP bars. Your critters gain EXP from defeating enemies or EXP pills from the shop!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	exp_pointer.visible = false
	level_pointer.visible = true
	uiDescText.append("These represent the level of the critter. Your critters level up with EXP while enemy levels increase the longer you play!")
	uiDescText.append("Levels directly influence a critter's stats, so make sure your levels are as high as possible!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	level_pointer.visible = false
	type_pointer.visible = true
	uiDescText.append("These represent the type of the critters!")
	uiDescText.append("Fire will deal more damage to grass, grass will deal more damage to water, and water will deal more damage to fire!")
	uiDescText.append("On the other hand, fire will deal less damage to water, grass will deal less damage to fire, and water will deal less damage to grass!")
	uiDescText.append("Type matchups are important for efficently taking down enemies, so make sure you plan around that!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	type_pointer.visible = false
	class_pointer.visible = true
	uiDescText.append("These represent the classes of the critters!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	enemyHPUI.visible = false
	type.visible = false
	partyHPUI.visible = false
	party.visible = false
	enemies.visible = false
	type_pointer.visible = false
	uiDescText.clear()
	class_pointer.visible = false
	classes.visible = true
	uiDescText.append("There are 3 types of classes: healer, tanker and attacker.")
	uiDescText.append("It's shown through these icons so you can choose which critters to prioritize first!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	enemyHPUI.visible = true
	partyHPUI.visible = true
	type.visible = true
	party.visible = true
	enemies.visible = true
	uiDescText.clear()
	class_pointer.visible = false
	level_pointer.visible = false
	classes.visible = false
	effect_pointer.visible = true
	uiDescText.append("The icons below represent a critter's status effects!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	effect_pointer.visible = false
	enemyHPUI.visible = false
	partyHPUI.visible = false
	party.visible = false
	type.visible = false
	enemies.visible = false
	burn.visible = true
	wateroff.visible = true
	vineoff.visible = true
	swordoff.visible = true
	shieldoff.visible = true
	uiDescText.append("The top 3 icons resemble damaging status effects. They can be inflicted on a critter by certain attacks.")
	uiDescText.append("Each effect has a type and they have different functionalities depending on the type of the critter it is applied on.")
	uiDescText.append("If the type is strong against the critter it is applied on, it will deal small damage and decrease the critter's attack.")
	uiDescText.append("If the type is weak against the critter it is applied on, it will do nothing.")
	uiDescText.append("If the type is the same as the critter it is applied on, it will heal and increase the critter's attack.")
	uiDescText.append("For example, burning a grass critter would damage it and decrease its attack while burning a water critter would do nothing.")
	uiDescText.append("And burning a fire critter would heal it and increase its attack.")
	uiDescText.append("The flame means the critter is burned, with its type being fire.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	burn.visible = false
	burnoff.visible = true
	waterdrop.visible = true
	wateroff.visible = false
	uiDescText.append("The water drop means the critter is soaked, with its type being water.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	waterdrop.visible = false
	wateroff.visible = true
	vine.visible = true
	vineoff.visible = false
	uiDescText.append("The vines means the critter is entangled, with its type being grass.")
	uiDescText.append("Each status effect lasts for 3 turns, indicated by the number to the right of the icon.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	vine.visible = false
	vineoff.visible = true
	sword.visible = true
	swordoff.visible = false
	uiDescText.append("The bottom 2 icons resemble a critter's stat stages and these effects are PERMANENT and will carry onto the next round.")
	uiDescText.append("The sword resembles a critter's attack. If it is intact, it will increase its critter's attack based on what stage it's in.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	sword.visible = false
	swordoff.visible = false
	sword_broken.visible = true
	uiDescText.append("If it is broken, it will decrease its critter's attack based on what stage it's in.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	swordoff.visible = true
	sword_broken.visible = false
	shield.visible = true
	shieldoff.visible = false
	uiDescText.append("The same goes for the shield, which affects defense. If it is intact, it will increase its critter's defense based on what stage it's in.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	shield.visible = false
	shieldoff.visible = false
	shield_broken.visible = true
	uiDescText.append("If it is broken, it will decrease its critter's defense based on what stage it's in.")
	uiDescText.append("The current state of a critter's attack and defense is shown through the number next to each icon.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	shield_broken.visible = false
	uiDescText.append("All status effects and attack and defense reductions can be reset with either a healing potion from the shop or a cleansing move from your critters.")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	shield_broken.visible = false
	burnoff.visible = false
	wateroff.visible = false
	vineoff.visible = false
	swordoff.visible = false
	shieldoff.visible = false
	uiDescText.clear()
	enemyHPUI.visible = true
	partyHPUI.visible = true
	party.visible = true
	enemies.visible = true
	type.visible = true
	
	uiDescText.append("Now, let's start the battle!")
	uiDescText.append("The battle will always begin with you using all your critters, followed by the enemies using moves of their own!")
	uiDescText.append("The goal is to remove all enemy critters by making all of their HP hit 0!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	uiTutTextNode.get_node("DescText").attackVector()
	battleMenu.visible = true
	uiDescText.append("This is your battle menu!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiDescText.clear()
	fire_critter.disabled = true
	uiDescText.append("And these are your critters!")
	uiDescText.append("These buttons allow you to choose which critter will perform an action!")
	uiDescText.append("Let's use the fire critter!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	fire_pointer.visible = true
	fire_critter.disabled = false
	await fire_critter.complete
	uiDescText.clear()
	fire_pointer.visible = false
	moves.disabled = true
	uiDescText.append("These buttons allow you to choose what action the critter will do!")
	uiDescText.append("Let's use a move!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	moves_pointer.visible = true
	moves.disabled = false
	await moves.complete
	moves_pointer.visible = false
	uiDescText.clear()
	uiDescText.append("These are the critter's moves! They are used to affect the battle, either through damaging enemies or supporting allies!")
	uiDescText.append("Let's choose this one!")
	move_1.disabled = true
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	crunch_pointer.visible = true
	move_1.disabled = false
	await move_1.complete
	uiDescText.clear()
	crunch_pointer.visible = false
	enemy_1.disabled = true
	uiDescText.append("These buttons allow us to choose an enemy to use the move on!")
	uiDescText.append("Let's attack this one!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	enemy_pointer.visible = true
	enemy_1.disabled = false
	await enemy_1.complete
	enemy_pointer.visible = false
	uiDescText.clear()
	uiDescText.append("Once you attack, a bar like this will appear!")
	action_command_sprite.visible = true
	uiDescText.append("Click when the black bar gets into the green zone to land a critical hit!")
	uiDescText.append("Like this!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	action_command_sprite.get_node("AnimationPlayer").play("actionCommandTutorial")
	await action_command_sprite.get_node("AnimationPlayer").animation_finished
	uiDescText.clear()
	action_command_sprite.visible = false
	uiDescText.append("You ready?")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiTutTextNode.visible = false
	battleMenu.useMove()
	battleMenu.spawnActionCommand()	
	uiTextNode.visible = true
	await battleMenu.complete
	uiTextNode.visible = false
	uiTutTextNode.visible = true
	uiTutTextNode.position = Vector2(0,225)
	uiTextNode.visible = true
	uiDescText.clear()
	uiTutTextNode.visible = true
	uiDescText.append("Congratulations, you've learned how to attack!")
	uiDescText.append("It seems that the enemy we just attacked gained a defense buff!")
	uiDescText.append("The attack must have activated its passive ability! Remember to check the enemies through the enemy index and come up with strategies to take them down!")
	uiDescText.append("Now, use your other critters and defeat the enemies!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	enemy_index_pointer.visible = false
	uiTutTextNode.visible = false
	uiTextNode.visible = true
	water_critter.disabled = false
	fire_critter.disabled = false
	moves.disabled = false
	enemy_1.disabled = false
	enemy_2.disabled = false
	enemy_3.disabled = false
	move_1.disabled = false
	items.disabled = false
	skip.disabled = false
	back1.disabled = false
	back2.disabled = false
	grass_critter.disabled = false
	water_critter.disabled = false
	grass_critter1.disabled = false
	water_critter1.disabled = false
	back3.disabled = false
	battleMenu.visible = true
	back4.disabled = false
	enemy_hp_bar.get_node("InfoButton").disabled = false
	enemy_hp_bar_2.get_node("InfoButton").disabled = false
	enemy_hp_bar_3.get_node("InfoButton").disabled = false
	critter_moves = true
	battleMenu.nextTurn()
	await battleMenu.turn_complete
	uiTutTextNode.visible = true
	uiTutTextNode.get_node("DescText").attackVector()
	uiTutTextNode.position = Vector2(0,-250)
	print("true")
	uiDescText.clear()
	uiDescText.append("Once you use all your critters, the enemies get their turn to attack!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiTutTextNode.visible = false
	enemyNode.enemy_turn()
	await enemyNode.turn_complete
	uiTutTextNode.visible = true
	uiDescText.clear()
	uiDescText.append("Once the enemies finish, it's your turn again. The cycle repeats until one side goes down.")
	uiDescText.append("Think you can handle it? Good luck!")
	uiTutTextNode.get_node("DescText").typeText(uiDescText)
	await uiTutTextNode.get_node("DescText").done_typing
	uiTutTextNode.visible = false
	tutorial = false
	battleMenu.startTurn()
	
	#uiDescText.append("Note: Fire attacks deals double damage to grass types and half damage to water types!")
	#uiDescText.append("Note: Water attacks deals double damage to fire types and half damage to grass types!")
	#uiDescText.append("Note: Grass attacks deals double damage to water types and half damage to fire types!")
	#uiDescText.append("Note: Normal attacks have no change depending on types!")
	#uiDescText.append("Once you choose your move a bar will appear!")
	#uiDescText.append("Click or hit space when the black bar goes over the green bar!")
	#uiDescText.append("Doing so will make your critters deal extra crit damage!")



	
func spawnWave():
	battleMenu.newWave = true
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
				
				if newEnemy.is_in_group("Attacker"):
					attacker.add_child(newEnemy)
				elif newEnemy.is_in_group("Tanker"):
					tanker.add_child(newEnemy)
				elif newEnemy.is_in_group("Healer"):
					healer.add_child(newEnemy)
				elif newEnemy.is_in_group("Boss"):
					boss.add_child(newEnemy)
				if !newEnemy.is_in_group("Boss"):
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

func startGame():
	partyNode.gold = 0
	enemyBattleSide.critters = []
	
	for currClassNode in enemyClassNodes:
		for currEnemy in currClassNode.get_children():
			currEnemy.queue_free()
			
	for currPartyCritter in partyCritterNodes:
		currPartyCritter.hp = currPartyCritter.maxHP
		currPartyCritter.visible = true
		enemyBattleSide.critters.append(currPartyCritter)
		
		if currPartyCritter.critterType == "Fire":
			currPartyCritter.moves = [
				"Fire Tail",
				"Burn Up",
				"Kindle Kiss",
				""
			]
		elif currPartyCritter.critterType == "Grass":
			currPartyCritter.moves = [
				"Uproot",
				"Vine Wall",
				"Life Dew",
				""
			]
		elif currPartyCritter.critterType == "Water":
			currPartyCritter.moves = [
				"Splash",
				"Bubble Shield",
				"Swift Current",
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
	battleMenu.items["Heal"] = 0
	battleMenu.items["Revive"] = 0
	
	battleMenu.inGameOver = false
	
	waves = [
		"Thornusk", "Ignarak", "Scarfin"
	]
	
	waveNum = 0
	spawnWave()
