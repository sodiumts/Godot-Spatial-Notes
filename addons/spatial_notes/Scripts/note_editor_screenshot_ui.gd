@tool
extends MarginContainer

signal screenshot_path_updated(newpath: String)

@onready var screenshot_pick = $ScreenshotPick
@onready var screenshot_display = $VBoxContainer/ScreenshotCont/ScreenshotDisplay
@onready var screenshot_container = $VBoxContainer/ScreenshotCont

@onready var but_add_screenshot = $VBoxContainer/AddScreenshotButton
@onready var but_rm_screenshot = $VBoxContainer/RemoveScreenshotButton
	
const NOTE_SCREENSHOT_PREVIEW = preload("res://addons/spatial_notes/Scenes/note_preview_screenshot.tscn")

var screenshot_path: String = ""

func load_existing_image(path: String):
	if not path:
		screenshot_container.visible = false
		screenshot_display.texture = null
		but_add_screenshot.visible = true
		but_rm_screenshot.visible = false
	else:
		screenshot_container.visible = true
		screenshot_display.texture = load(path)
		screenshot_path = path
		but_add_screenshot.visible = false
		but_rm_screenshot.visible = true
	
func _on_button_pressed() -> void:
	screenshot_pick.popup_centered()

func _on_screenshot_pick_file_selected(path: String) -> void:
	screenshot_display.texture = load(path)
	screenshot_path_updated.emit(path)
	screenshot_path = path


func _spawn_screenshot_preview() -> void:
	if not screenshot_display.texture:
		return
	
	var window = NOTE_SCREENSHOT_PREVIEW.instantiate()
	var texRect = window.get_node("MarginContainer/VBoxContainer/PanelContainer/TextureRect")
	window.screenshot_path = ProjectSettings.globalize_path(screenshot_path)
	texRect.texture = screenshot_display.texture
	get_tree().root.add_child(window)
	window.popup_centered()

func _on_screenshot_display_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MouseButton.MOUSE_BUTTON_LEFT:
		_spawn_screenshot_preview()


func _on_remove_screenshot_button_pressed() -> void:
	screenshot_path_updated.emit("")
	screenshot_display.texture = null
	screenshot_container.visible = false
	
	but_add_screenshot.visible = true
	but_rm_screenshot.visible = false
