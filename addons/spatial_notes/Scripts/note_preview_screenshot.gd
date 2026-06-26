@tool
extends Window

@export var screenshot_path: String = ""

func _on_close_requested() -> void:
	queue_free()


func _on_button_pressed() -> void:
	if FileAccess.file_exists(screenshot_path):
		OS.shell_open(screenshot_path)
	else:
		print("File not found")
