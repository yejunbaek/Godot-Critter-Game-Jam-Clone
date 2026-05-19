extends Node2D

@onready var battleMenu = get_parent()
@onready var battleScene = battleMenu.get_parent()
@onready var enemyNode = battleScene.get_node("Enemies")
@onready var movesNode = get_node("Moves")
@onready var passiveNode = get_node("Passive")
@onready var moveDesc = get_node("MoveDesc")
@onready var timer = get_node("Timer")

@onready var moveButtons = [
	movesNode.get_node("Move1"),
	movesNode.get_node("Move2"),
	movesNode.get_node("Move3"),
	movesNode.get_node("Move4")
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

var hasExited = false

func _ready() -> void:
	timer.timeout.connect(hideUI)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("action") and battleMenu.inEnemyIndex:
		battleMenu.inEnemyIndex = false
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 0, 0.5)
		tween.play()
		
		timer.start(0.5)

func updateUI(critter):
	battleMenu.canInput = false
	battleMenu.inEnemyIndex = true
	
	var critterName = critter.enemy_name
	var critterInfo = moveDesc.enemies[critterName]
	
	get_node("CritterName").text = critterName
	get_node("EnemyHPBar").enemy = critter
	get_node("EnemyHPBar").updateHP()
	get_node("Attack").text = "Attack: " + str(critter.current_attack)
	get_node("Defense").text = "Defense: " + str(critter.current_defense)
	get_node("MoveDesc").updateUI(null)
	
	for i in 4:
		if critterInfo[0][i] != "":
			moveButtons[i].visible = true
			moveButtons[i].text = critterInfo[0][i]
		else:
			moveButtons[i].visible = false
			
	var critterPassive = critterInfo[1]
	passiveNode.get_node("PassiveName").text = critterPassive
	passiveNode.get_node("PassiveDesc").text = moveDesc.passives[critterPassive]
				
	var newHPEnemy = enemyNodes.get(critterName)[0].instantiate()
	newHPEnemy.scale = enemyNodes.get(critterName)[1]
	
	if enemyNodes.get(critterName)[2] == null:
		newHPEnemy.position = Vector2(141.333, -14.667)
	else:
		newHPEnemy.position = enemyNodes.get(critterName)[2]
	
	for barNode in get_node("EnemyHPBar").get_children():
		if not barNode.is_in_group("UINode"):
			barNode.queue_free()
	
	get_node("EnemyHPBar").add_child(newHPEnemy)
	
	modulate.a = 0
	visible = true
	
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1, 0.5)
	tween.play()

func hideUI():
	if not battleMenu.inEnemyIndex:
		battleMenu.canInput = true
		battleMenu.inEnemyIndex = false

		visible = false
