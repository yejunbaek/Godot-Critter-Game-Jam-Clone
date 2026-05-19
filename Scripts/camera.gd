extends Camera2D

@export var decay := 0.8
@export var max_offset := Vector2(20,20)
@export var max_rot := 0.1

var strength := 0.0
var power := 2

func shake():
	var amount = pow(strength, power)
	rotation = max_rot * amount *randf_range(-1,1)
	offset.x = max_offset.x * amount *randf_range(-1,1)
	offset.y = max_offset.y * amount *randf_range(-1,1)
	
func _process(delta):
	if strength:
		strength = max(strength - decay * delta, 0)
		shake()
		
func add(amount):
	strength = min(strength + amount, 1)
	
func _ready():
	randomize()

func new_offset(new_offset):
	max_offset = new_offset
