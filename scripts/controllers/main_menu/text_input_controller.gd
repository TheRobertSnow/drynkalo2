extends TextEdit

func _gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed():
		if event.keycode == Key.KEY_ENTER:
			var player_name = text
			GameManager.add_player(player_name)
			set_caret_line(0)
			set_caret_column(0)
			text = ""
			accept_event() # Cancel default event handling