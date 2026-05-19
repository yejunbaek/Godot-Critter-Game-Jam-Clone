extends Node2D

func updateUI():
	for i in get_children():
		if i.is_in_group("UINode"):
			i.updateUI()
