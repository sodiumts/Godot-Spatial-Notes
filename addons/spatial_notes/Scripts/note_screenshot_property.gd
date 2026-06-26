extends EditorProperty

const NOTE_EDITOR_SCREENSHOT_UI = preload("res://addons/spatial_notes/Scenes/note_editor_screenshot_ui.tscn")

var screenshot_panel: Control

func _init() -> void:
	screenshot_panel = NOTE_EDITOR_SCREENSHOT_UI.instantiate()
	
	add_child(screenshot_panel)
	add_focusable(screenshot_panel)
	
	screenshot_panel.screenshot_path_updated.connect(func(newpath):
		emit_changed("screenshot_path", newpath)
		)

func _ready() -> void:
	label = ""
	name_split_ratio = 0.0

func _update_property() -> void:
	var obj = get_edited_object()
	if obj == null:
		return
		
	var path = obj.get("screenshot_path")
	screenshot_panel.load_existing_image(path)
