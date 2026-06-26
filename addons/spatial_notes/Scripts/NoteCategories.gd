@tool
class_name NoteCategories
extends Resource

const PATH := "res://addons/spatial_notes/categories.tres"

@export var names: PackedStringArray = PackedStringArray(["Bug", "Art", "Layout"])

static var _cached: NoteCategories

static func instance() -> NoteCategories:
	if _cached == null:
		if ResourceLoader.exists(PATH):
			_cached = ResourceLoader.load(PATH) as NoteCategories
		else:
			_cached = NoteCategories.new()
			ResourceSaver.save(_cached, PATH)
	return _cached
	
func add(name: String) -> void:
	name = name.strip_edges()
	if name == "" or name in names:
		return
	names.append(name)
	_persist()

func remove(name: String) -> void:
	var i := names.find(name)
	if i != -1:
		names.remove_at(i)
		_persist()

func _persist() -> void:
	ResourceSaver.save(self, PATH)
	emit_changed()
