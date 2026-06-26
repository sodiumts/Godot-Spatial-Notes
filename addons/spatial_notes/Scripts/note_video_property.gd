extends EditorProperty

const NOTE_EDITOR_VIDEO_UI = preload("res://addons/spatial_notes/Scenes/note_editor_video_ui.tscn")

var video_panel: Control

func _init() -> void:
	video_panel = NOTE_EDITOR_VIDEO_UI.instantiate()
	
	add_child(video_panel)
	add_focusable(video_panel)
	
	video_panel.video_path_updated.connect(func(newpath):
		emit_changed("video_path", newpath)
		)

func _ready() -> void:
	label = ""
	name_split_ratio = 0.0

func _update_property() -> void:
	var obj = get_edited_object()
	if obj == null:
		return
		
	var path = obj.get("video_path")
	video_panel.load_existing_image(path)
