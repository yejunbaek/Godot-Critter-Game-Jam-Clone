extends Node2D

var tank_chance = randf()
var enemies
var count = 0
var enemy_type
var ally_type

signal anim_done

func effect_anim(critter,effect):
	if effect == "hit":
		critter.hit.play("hit")
		await critter.hit.animation_finished
	elif effect == "atkinc":
		critter.atkup.play("atkup")
		await critter.atkup.animation_finished
	elif effect == "atkdec":
		critter.atkdown.play("atkdown")
		await critter.atkdown.animation_finished
	elif effect == "definc":
		critter.defup.play("defup")
		await critter.defup.animation_finished
	elif effect == "defdec":
		critter.defdown.play("defdown")
		await critter.defdown.animation_finished
	elif effect == "heal":
		critter.heal.play("heal")
		await critter.heal.animation_finished
	emit_signal("anim_done")

func tank_prio(stage, stage_count):
	enemies = get_parent().enemies
	tank_chance = randf()
	count += 1
	if stage_count == 1 and tank_chance <= 0.4: return true
	if stage >= 3 and tank_chance <= 0.25: return true
	if stage == 6 or stage == -6: return false
	for enemy in enemies:
		if enemy.is_red():
			if tank_chance <= 0.8:
				return true
		elif enemy.is_orange():
			if tank_chance <= 0.7:
				return true
		elif tank_chance <= 0.4:
			return true
	return false


func attack_prio(type):
	enemy_type = type
	var enemies = get_parent()
	var hp_chance = 1
	var normal_chance = randf()
	var count = 0
	var critter_size = enemies.critters.size()
	var not_targeted = []
	var overall_chance = randf()
	
	for critter in enemies.critters:
		if critter.is_targeted == false:
			not_targeted.append(critter)
		
	critter_size = not_targeted.size()
	
	for critter in not_targeted:
		count += 1
		var type_multiplier = 1
		if critter.hp < roundi(critter.maxHP*0.2):
			hp_chance = 1.5
		elif critter.hp < roundi(critter.maxHP*0.5):
			hp_chance = 1.3
		if enemies.type_interaction(enemy_type, critter.critterType) == 2:
			type_multiplier = 2
			if overall_chance < (1.0/critter_size) * type_multiplier * hp_chance:
				return critter
		elif enemies.type_interaction(enemy_type, critter.critterType) == 0.5:
			type_multiplier = 0.8
			if overall_chance < (1.0/critter_size) * type_multiplier * hp_chance:
				return critter
		elif enemies.type_interaction(enemy_type, critter.critterType) == 1:
			if overall_chance < (1.0/critter_size) * type_multiplier * hp_chance:
				return critter
		if overall_chance <= (1.0/critter_size) * count:
			return critter
