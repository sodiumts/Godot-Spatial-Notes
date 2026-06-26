@tool
extends MarginContainer

func _on_button_pressed() -> void:
#
	EditorInterface.set_main_screen_editor("3D")
	
	await get_tree().process_frame
	await get_tree().process_frame
	
	EditorInterface.get_editor_viewport_3d().get_parent().grab_focus()
	
	var key_ev := InputEventKey.new()
	key_ev.keycode = KEY_F
	key_ev.pressed = true
	Input.parse_input_event(key_ev)
	
