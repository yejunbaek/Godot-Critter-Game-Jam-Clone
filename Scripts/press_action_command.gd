extends Node2D

var crit = false

@onready var battleMenu = get_parent()
@onready var critZone = get_node("CritZone")
@onready var bar = get_node("Bar")
@onready var timer = get_node("Timer")

var barMoveSec = 1.5
var critSize = 1.5
var canInput = true
var barTween
var removeNode = false
var barReachedEnd = true

func _ready() -> void:
	critZone.scale = Vector2(critSize, 1)
	critZone.position = Vector2(randi_range(-100, 400), 0)
	
	barTween = create_tween()
	barTween.tween_property(bar, "position", Vector2(442, 0), barMoveSec)
	
	timer.timeout.connect(nextPartyTurn)
	
	timer.start(barMoveSec)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("action") and canInput:
		canInput = false
		barReachedEnd = false
		
		battleMenu.attack(crit)
		
		if barTween:
			barTween.stop()
			
		timer.stop()
		nextPartyTurn()
			
func nextPartyTurn():
	if not removeNode:
		if barReachedEnd:
			battleMenu.attack(false)
		
		removeNode = true
		var endTween = create_tween()
		endTween.tween_property(self, "modulate:a", 0, 0.5)
		timer.start(0.5)
	else:
		self.queue_free()

func _on_crit_zone_area_entered(area: Area2D) -> void:
	if area.is_in_group("CritBar"):
		crit = true

func _on_crit_zone_area_exited(area: Area2D) -> void:
	if area.is_in_group("CritBar"):
		crit = false
