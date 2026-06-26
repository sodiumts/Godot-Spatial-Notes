@tool
extends MarginContainer

signal video_path_updated(newpath: String)
signal kick_video()

@onready var video_pick = $VideoPick
@onready var video_display = $VBoxContainer/VideoCont/AspectRatioContainer/VideoDisplay
@onready var video_container = $VBoxContainer/VideoCont
@onready var video_aspect = $VBoxContainer/VideoCont/AspectRatioContainer

@onready var but_add_video = $VBoxContainer/AddVideoButton
@onready var but_rm_video = $VBoxContainer/RemoveVideoButton
	
const NOTE_VIDEO_PREVIEW = preload("res://addons/spatial_notes/Scenes/note_preview_video.tscn")

var video_path : String

func load_existing_image(path: String):
	if not path:
		video_container.visible = false
		video_display.stream = null
		but_add_video.visible = true
		but_rm_video.visible = false
	else:
		video_container.visible = true
		video_display.stream = load(path)
		video_path = path
		but_add_video.visible = false
		but_rm_video.visible = true
		kick_video.emit()
	
func _on_button_pressed() -> void:
	video_pick.popup_centered()

func _on_video_pick_file_selected(path: String) -> void:
	video_display.stream = load(path)
	video_path = path
	video_path_updated.emit(path)
	
	kick_video.emit()


func _spawn_video_preview() -> void:
	if not video_display.stream:
		return
			
	var window = NOTE_VIDEO_PREVIEW.instantiate()
	var texRect = window.get_node("MarginContainer/VBoxContainer/VideoContainer/AspectRatioContainer/VideoStreamPlayer")
	
	window.video_path =  ProjectSettings.globalize_path(video_path)
	texRect.stream = video_display.stream
	get_tree().root.add_child(window)
	window.popup_centered()

func _on_video_display_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
		_spawn_video_preview()


func _on_remove_video_button_pressed() -> void:
	video_path_updated.emit("")
	video_display.stream = null
	video_container.visible = false
	
	but_add_video.visible = true
	but_rm_video.visible = false
