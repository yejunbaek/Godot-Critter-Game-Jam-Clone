extends Node2D

@export var gold = 1000
@export var items = {
	"potion": 0,
	"res_pot": 0,
	"atk_gloves": 0
}

func income(wave):
	gold += 50 + 50 * wave
