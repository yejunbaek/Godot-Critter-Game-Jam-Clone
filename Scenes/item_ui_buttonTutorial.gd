extends TextureButton

@onready var moveUI = get_parent()
@onready var battleMenu = moveUI.get_parent()
@onready var partyCritterMoveUI = battleMenu.get_node("PartyCritterMoveUI")
@onready var enemyCritterUI = battleMenu.get_node("EnemyCritterUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")
@onready var tutorial: Node2D = $"../../.."

@export var itemNum = 0
@export var backTypeNum = 0

var canSelect = true
signal complete
func updateUI():
	if battleMenu.items[name] > 0:
		modulate.a = 1
	else:
		modulate.a = 0.5
		
	canSelect = (battleMenu.items[name] > 0)
	get_node("InvText").text = str(battleMenu.items[name])

func _on_pressed() -> void:
	if battleMenu.canInput and canSelect:
		battleMenu.canInput = false
		battleMenu.currItem = itemNum
		partyCritterMoveUI.get_node("Back").backType = backTypeNum
		partyCritterMoveUI.updateUI(itemNum == 6)
		
		var tween = create_tween().set_parallel()
		tween.tween_property(moveUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		tween.tween_property(partyCritterMoveUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		prompt.text = "SELECT A CRITTER"
		
		tween.play()
		if tutorial.tutorial:
			emit_signal("complete")
		menuTimer.start(0.25)
