@tool
extends EditorInspectorPlugin

const NoteScreenshotProperty = preload("res://addons/spatial_notes/Scripts/note_screenshot_property.gd")
const NoteVideoProperty = preload("res://addons/spatial_notes/Scripts/note_video_property.gd")

func _can_handle(object: Object) -> bool:
	return object is NoteNode
	

func _parse_property(object: Object, type: Variant.Type, name: String, hint_type: PropertyHint, hint_string: String, usage_flags: int, wide: bool) -> bool:
	if name == "screenshot_path":
		add_property_editor(name, NoteScreenshotProperty.new())
		return true
	if name == "video_path":
		add_property_editor(name, NoteVideoProperty.new())
		return true
	return false
