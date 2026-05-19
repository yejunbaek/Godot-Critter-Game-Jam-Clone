extends Node2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func playAnim():
	animation_player.play("actionCommandTutorial")
	
