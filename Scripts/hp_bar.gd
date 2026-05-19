extends Node2D

@onready var critter = null
@onready var label = get_node("HPText")
@onready var lvLabel = get_node("LvlText")
@onready var hpBar = get_node("HPBar")
@onready var xpBar = get_node("XPBar")

@export var isIntermissionUI = false

@onready var grass: Sprite2D = $Vine
@onready var water: Sprite2D = $Waterdrop
@onready var fire: Sprite2D = $Burn

@onready var label_type: Label = $Label2


var xMax = 1.8
var ogY = 0.15

var oldLevel = 1

func _ready() -> void:
	xMax = get_node("HPBar").scale.x
	ogY = get_node("HPBar").scale.y
	grass.visible = false
	water.visible = false
	fire.visible = false

func updateHP():
	if not isIntermissionUI:
		if name == "FireHP":
			critter = get_parent().get_parent().get_node("Party").get_node_or_null("FireCritter")
		elif name == "GrassHP":
			critter = get_parent().get_parent().get_node("Party").get_node_or_null("GrassCritter")
		elif name == "WaterHP":
			critter = get_parent().get_parent().get_node("Party").get_node_or_null("WaterCritter")
	else:
		if name == "FireHP":
			critter = get_parent().get_parent().get_parent().get_parent().get_parent().get_parent().get_node("Party").get_node_or_null("FireCritter")
		elif name == "GrassHP":
			critter = get_parent().get_parent().get_parent().get_parent().get_parent().get_parent().get_node("Party").get_node_or_null("GrassCritter")
		elif name == "WaterHP":
			critter = get_parent().get_parent().get_parent().get_parent().get_parent().get_parent().get_node("Party").get_node_or_null("WaterCritter")
	
	if critter != null:
		print("update")
		get_node("LvlText").text = ("Lv " + str(critter.level))
		
		if critter.hp > 0:
			print("update2")
			get_node("HPText").text = str(critter.hp) + "/" + str(critter.maxHP)
			
			print((float(critter.hp)/critter.maxHP) * xMax)
			print((float(critter.exp)/critter.max_exp) * xMax)
			
			print("---")
			print(critter.max_exp)
			
			if float(critter.hp)/critter.maxHP >= 0.5:
				get_node("HPBar").modulate = Color(1,1,1)
			elif float(critter.hp)/critter.maxHP >= 0.3:
				get_node("HPBar").modulate = Color(1,0.5,0)
			elif float(critter.hp)/critter.maxHP > 0:
				get_node("HPBar").modulate = Color(1,0,0)
			
			if oldLevel != critter.level:
				oldLevel = critter.level
				get_node("XPBar").modulate = Color(0, 1, 1)
			
			var tween = create_tween().set_parallel()
			tween.tween_property(get_node("HPBar"), "scale", Vector2((float(critter.hp)/critter.maxHP) * xMax, ogY), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.tween_property(get_node("XPBar"), "scale", Vector2((float(critter.exp)/float(critter.max_exp)) * xMax, 0.1), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			tween.tween_property(get_node("XPBar"), "modulate", Color(0, 0.5, 0.5), 1)
			tween.play()
			
			self.visible = true
		else:
			get_node("HPBar").modulate = Color(0,0,0)
			self.visible = false
			
		critter.changeHP(0)

func show_type():
	if critter != null:
		if critter.is_in_group("Fire"):
			label_type.text = "FIRE"
			fire.visible = true
		elif critter.is_in_group("Water"):
			label_type.text = "WATER"
			water.visible = true
		elif critter.is_in_group("Grass"):
			label_type.text = "GRASS"
			grass.visible = true


func update_effects():
	var burnEffect = get_node("burnEffect")
	var soakEffect = get_node("soakEffect")
	var entangleEffect = get_node("entangleEffect")
	var atkEffect = get_node("attackEffect")
	var defEffect = get_node("defenseEffect")
	if critter != null:
		atkEffect.update_atk_effect(critter.attack_stage)
		defEffect.update_def_effect(critter.defense_stage)
		burnEffect.update_burn_effect(critter.effects["Burned"])
		entangleEffect.update_entangle_effect(critter.effects["Entangled"])
		soakEffect.update_soak_effect(critter.effects["Soaked"])
