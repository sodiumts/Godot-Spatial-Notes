@tool
extends Window

signal kick_video()

@export var video_path: String

@onready var play_pause_button : Button = $MarginContainer/VBoxContainer/ControlContainer/MarginContainer/HBoxContainer/PlayPauseButton
@onready var time_text : Label = $MarginContainer/VBoxContainer/ControlContainer/MarginContainer/HBoxContainer/TimeText
@onready var time_slider : HSlider = $MarginContainer/VBoxContainer/ControlContainer/MarginContainer/HBoxContainer/TimeSlider
@onready var video_player : VideoStreamPlayer = $MarginContainer/VBoxContainer/VideoContainer/AspectRatioContainer/VideoStreamPlayer

@onready var play_icon = get_theme_icon("MainPlay", "EditorIcons")
@onready var pause_icon = get_theme_icon("Pause", "EditorIcons")

var playing : bool
var was_paused : bool
var video_length : float

func _on_close_requested() -> void:
	queue_free()

func _reset_video_player() -> void:
	video_player.play()
	video_player.set_paused(false)
	await get_tree().create_timer(0.05).timeout
	video_player.set_paused(true)

func _ready() -> void:	
	_reset_video_player()
	video_length = video_player.get_stream_length()
	
	time_text.text = _get_formatted_time(0) + "-" + _get_formatted_time(video_length)
	time_slider.max_value = video_length
	play_pause_button.icon = play_icon
	
func _get_formatted_time(time : int) -> String:
	var total = int(time)
	var hours = total / 3600
	var minutes = (total % 3600) / 60
	var seconds = total % 60
	
	return "%02d:%02d:%02d" % [hours, minutes, seconds]
	
func _process(delta: float) -> void:
	if not playing or video_player.paused: return
	var video_position = video_player.get_stream_position()
	time_text.text = _get_formatted_time(video_position) + "-" + _get_formatted_time(video_length)
	time_slider.value = video_position
	
func _on_play_pause_button_pressed() -> void:
	if playing:
		playing = false
		play_pause_button.icon = play_icon
		video_player.set_paused(true)
	else:
		playing = true
		play_pause_button.icon = pause_icon
		video_player.play()
		video_player.set_paused(false)


func _on_time_slider_drag_started() -> void:
	if video_player.paused:
		was_paused = true
	else:
		video_player.set_paused(true)
		was_paused = false


func _on_time_slider_drag_ended(value_changed: bool) -> void:
	video_player.set_stream_position(time_slider.value)
	if not was_paused:
		video_player.set_paused(false)


func _on_time_slider_value_changed(value: float) -> void:
	video_player.set_stream_position(time_slider.value)
	time_text.text = _get_formatted_time(value) + "-" + _get_formatted_time(video_length)


func _on_video_stream_player_finished() -> void:
	playing = false
	time_slider.value = 0.0
	play_pause_button.icon = play_icon
	_reset_video_player()


func _on_open_in_system_pressed() -> void:
	if FileAccess.file_exists(video_path):
		OS.shell_open(video_path)
	else:
		print("File not found")
