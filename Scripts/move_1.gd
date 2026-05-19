extends Button

@onready var moveUI = get_parent()
@onready var moveDesc = moveUI.get_node("MoveDesc")
@onready var battleMenu = moveUI.get_parent()
@onready var partyCritterMoveUI = battleMenu.get_node("PartyCritterMoveUI")
@onready var enemyCritterUI = battleMenu.get_node("EnemyCritterUI")
@onready var prompt = battleMenu.get_node("Prompt")
@onready var menuTimer = battleMenu.get_node("Timer")

signal complete

@onready var enemySelectButtons = [
	enemyCritterUI.get_node("Enemy1"),
	enemyCritterUI.get_node("Enemy2"),
	enemyCritterUI.get_node("Enemy3")
]

func _on_pressed() -> void:
	if battleMenu.canInput:
		battleMenu.canInput = false
		battleMenu.currAttack = text
		for i in enemySelectButtons:
			i.updateUI()
		
		var tween = create_tween().set_parallel()
		tween.tween_property(moveUI, "position", Vector2(0, 250), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
		
		print(battleMenu.moves[text][3])
		
		if battleMenu.moves[text][3] == "self":
			battleMenu.attackedEnemyNode = battleMenu.critterNode
			battleMenu.useMove()
			battleMenu.attack(false)
		if battleMenu.moves[text][3] == "party":
			tween.tween_property(partyCritterMoveUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			prompt.text = "SELECT A CRITTER"
		if battleMenu.moves[text][3] == "enemies":
			tween.tween_property(enemyCritterUI, "position", Vector2(0, 0), 0.25).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			prompt.text = "SELECT AN ENEMY"
			
		tween.play()
		menuTimer.start(0.25)
		emit_signal("complete")


func _on_mouse_entered() -> void:
	moveDesc.updateUI(battleMenu.moves[text], text)
