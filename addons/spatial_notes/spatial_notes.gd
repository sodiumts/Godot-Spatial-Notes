@tool
extends EditorPlugin

var dock
var dock_scene
var inspector_plugin

const NoteInspector = preload("res://addons/spatial_notes/Scripts/note_inspector.gd")

var note_inspector: NoteInspector

func _enter_tree() -> void:	
	dock_scene = preload("res://addons/spatial_notes/Scenes/note_dock.tscn").instantiate()
	#
	dock = EditorDock.new()
	dock.add_child(dock_scene)
	#
	dock.title = "Developer Notes"
	dock.default_slot = EditorDock.DOCK_SLOT_RIGHT_UR
	#
	dock.available_layouts = EditorDock.DOCK_LAYOUT_VERTICAL | EditorDock.DOCK_LAYOUT_FLOATING
	
	add_dock(dock)
	
	note_inspector = NoteInspector.new()
	
	add_inspector_plugin(note_inspector)
	
func _exit_tree() -> void:
	if note_inspector:
		remove_inspector_plugin(note_inspector)
		
	if dock:
		remove_dock(dock)
		dock.queue_free()
