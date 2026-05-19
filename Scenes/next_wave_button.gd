extends Button

@onready var mainIntermissionUI = get_parent()
@onready var waveIntermissionUI = mainIntermissionUI.get_parent()
@onready var battleMenuUI = waveIntermissionUI.get_parent()
@onready var battle_scene: Node2D = $"../../../.."
signal complete

func _on_pressed() -> void:
	if waveIntermissionUI.canInput:
		waveIntermissionUI.canInput = false
		mainIntermissionUI.hideUI()
		emit_signal("complete")
		#add time if its a boss round like 1.5 second wait
		if battle_scene.boss_round:
			await get_tree().create_timer(1.5).timeout
		battleMenuUI.get_parent().get_node("NewWaveUI").showUI()
		
		var tween = create_tween()
		tween.tween_property(waveIntermissionUI, "modulate:a", 0, 1)
		tween.play()
		
		battleMenuUI.inIntermission = false
		battleMenuUI.startTurn()
