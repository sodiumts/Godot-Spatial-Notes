@tool
class_name NoteNode
extends MeshInstance3D

enum NoteStatus {OPEN, IN_PROGRESS, CLOSED}

@export var noteStatus: NoteStatus = NoteStatus.OPEN :
	set(state):
		noteStatus = state
		_on_status_changed()
		bus.changed.emit.call_deferred()
		
@export var noteCategory: String = "" :
	set(cat):
		noteCategory = cat
		_on_category_changed()
@export_multiline var description: String = ""

@export var screenshot_path: String = ""
@export var video_path: String = ""
@export var audio_path: String = ""

var label: Label3D
var mat: Material

class _Bus extends RefCounted:
	signal changed

static var bus := _Bus.new()

func _validate_property(property: Dictionary) -> void:
	if property.name == "noteCategory":
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(NoteCategories.instance().names)

func _enter_tree() -> void:
	if Engine.is_editor_hint():
		bus.changed.emit.call_deferred()
		renamed.connect(func(): bus.changed.emit.call_deferred())
		mat = preload("res://addons/spatial_notes/Materials/marker_mat.tres")

func _exit_tree() -> void:
	if Engine.is_editor_hint():
		bus.changed.emit.call_deferred()

func _ready() -> void:
	if Engine.is_editor_hint():
		NoteCategories.instance().changed.connect(notify_property_list_changed)
	if has_node("Label3D"):
		label = %Label3D
		return
	
	self.mesh = QuadMesh.new()
	self.set_surface_override_material(0, mat)
	
	label = Label3D.new()
	label.name = "Label3D"
	label.text = name
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y

	add_child(label, false, Node.INTERNAL_MODE_BACK)
	label.position = Vector3(0, 0.7, 0)

	if Engine.is_editor_hint():
		label.owner = get_tree().edited_scene_root
	
	renamed.connect(_on_node_renamed)
	
	_on_status_changed()
	_on_category_changed()

func _on_node_renamed() -> void:
	if label:
		label.text = name

func _on_status_changed() -> void:
	var color: Color
	match noteStatus:
		NoteStatus.OPEN:
			color = Color.PALE_VIOLET_RED
		NoteStatus.IN_PROGRESS:
			color = Color.YELLOW
		NoteStatus.CLOSED:
			color = Color.PALE_GREEN
			
	set_instance_shader_parameter("color_status", color)
	
func _on_category_changed() -> void:
	if noteCategory == "":
		set_instance_shader_parameter("color_category", Color.MINT_CREAM)
