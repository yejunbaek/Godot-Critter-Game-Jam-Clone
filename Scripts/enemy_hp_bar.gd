extends Node2D

@onready var enemy = null
@onready var label = get_node("Label")
@onready var lvLabel = get_node("LvLabel")
@onready var hpBar = get_node("HPBar")

@export var isInfoBar = false
@export var isTutorialBar = false

@onready var attack: Sprite2D = $Attack
@onready var defense: Sprite2D = $Defense
@onready var support: Sprite2D = $Support
@onready var boss: Sprite2D = $BossClass


@onready var label_type: Label = $Label2
@onready var label_class: Label = $Label3



@onready var grass = get_node("Vine")
@onready var water = get_node("Waterdrop")
@onready var fire = get_node("Burn")
@onready var normal_type: Sprite2D = $NormalType


var xMax = 1.8
var ogY = 1.8

var Class
var Type

func _ready() -> void:
	xMax = hpBar.scale.x
	ogY = hpBar.scale.y
	grass.visible = false
	water.visible = false
	fire.visible = false
	attack.visible = false
	defense.visible = false
	support.visible = false
	normal_type.visible = false
	boss.visible = false
	if isInfoBar:
		get_node("InfoButton").queue_free()

func updateHP():
	if enemy != null:
		lvLabel.text = ("Lv " + str(enemy.level))
		
		if enemy.current_hp > 0:
			label.text = str(enemy.current_hp) + "/" + str(enemy.max_hp)
			
			var tween = create_tween()
			tween.tween_property(hpBar, "scale", Vector2((float(enemy.current_hp)/enemy.max_hp) * xMax, ogY), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.play()
			
			if float(enemy.current_hp)/enemy.max_hp >= 0.5:
				get_node("HPBar").modulate = Color(1,1,1)
			elif float(enemy.current_hp)/enemy.max_hp >= 0.3:
				get_node("HPBar").modulate = Color(1,0.5,0)
			elif float(enemy.current_hp)/enemy.max_hp > 0:
				get_node("HPBar").modulate = Color(1,0,0)
		else:
			get_node("HPBar").modulate = Color(0,0,0)
			self.visible = false

func show_type(enemy_type):
	print(enemy)
	if enemy != null:
		if enemy_type == "Fire":
			water.visible = false
			grass.visible = false
			normal_type.visible = false
			fire.visible = true
			label_type.text = "FIRE"
		elif enemy_type == "Water":
			fire.visible = false
			normal_type.visible = false
			grass.visible = false
			water.visible = true
			label_type.text = "WATER"
		elif enemy_type == "Grass":
			water.visible = false
			normal_type.visible = false
			fire.visible = false
			grass.visible = true
			label_type.text = "GRASS"
		elif enemy_type == "Normal":
			water.visible = false
			grass.visible = false
			fire.visible = false
			normal_type.visible = true
			label_type.text = "NORMAL"
		if enemy.is_in_group("Attacker"):
			attack.visible = true
			defense.visible = false
			boss.visible = false
			support.visible = false
			label_class.text = "ATTACK"
		elif enemy.is_in_group("Tanker"):
			defense.visible = true
			attack.visible = false
			boss.visible = false
			support.visible = false
			label_class.text = "TANK"
		elif enemy.is_in_group("Healer"):
			attack.visible = false
			defense.visible = false
			boss.visible = false
			support.visible = true
			label_class.text = "HEAL"
		elif enemy.is_in_group("Boss"):
			attack.visible = false
			defense.visible = false
			support.visible = false
			boss.visible = true
			label_class.text = "BOSS"

func update_effects():
	if enemy != null:
		var burnEffect = get_node("burnEffect")
		var soakEffect = get_node("soakEffect")
		var entangleEffect = get_node("entangleEffect")
		var atkEffect = get_node("attackEffect")
		var defEffect = get_node("defenseEffect")
		atkEffect.update_atk_effect(enemy.attack_stage)
		defEffect.update_def_effect(enemy.defense_stage)
		burnEffect.update_burn_effect(enemy.effects["Burned"])
		entangleEffect.update_entangle_effect(enemy.effects["Entangled"])
		soakEffect.update_soak_effect(enemy.effects["Soaked"])
