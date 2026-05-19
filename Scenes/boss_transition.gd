extends Control

@onready var texture_rect: TextureRect = $TextureRect
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	texture_rect.visible = false
	
func set_next_animation(fade_out):
	if fade_out:
		animation_player.queue("fade_out")
	else:
		animation_player.queue("fade_in")
