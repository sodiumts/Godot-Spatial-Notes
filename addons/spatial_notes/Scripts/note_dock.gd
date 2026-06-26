@tool
extends MarginContainer

@onready var open_list: VBoxContainer = $VBoxContainer/OpenNotes/VBoxContainer
@onready var progress_list: VBoxContainer = $VBoxContainer/ProgressNotes/VBoxContainer
@onready var closed_list: VBoxContainer = $VBoxContainer/ClosedNotes/VBoxContainer

@onready var cat_input: LineEdit = $"VBoxContainer/Category Settings/VBoxContainer/HBoxContainer/CatName"
@onready var cat_add_button: Button = $"VBoxContainer/Category Settings/VBoxContainer/HBoxContainer/AddCat"
@onready var cat_list: VBoxContainer = $"VBoxContainer/Category Settings/VBoxContainer/List"

var _refresh_queued := false

func _ready() -> void:
	NoteNode.bus.changed.connect(queue_refresh)
	NoteCategories.instance().changed.connect(_on_categories_changed)
	cat_add_button.pressed.connect(_on_add_category)
	_rebuild_category_manager()
	refresh()

func _on_categories_changed() -> void:
	_rebuild_category_manager()
	var root := EditorInterface.get_edited_scene_root()
	if root:
		for note in root.find_children("*", "NoteNode", true, false):
			note.notify_property_list_changed()
			
func _on_add_category() -> void:
	NoteCategories.instance().add(cat_input.text)
	cat_input.clear()

func _rebuild_category_manager() -> void:
	for c in cat_list.get_children():
		c.queue_free()
	for name in NoteCategories.instance().names:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.text = name
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var rm := Button.new()
		rm.text = "✕"
		rm.pressed.connect(_on_remove_category.bind(name))
		row.add_child(label)
		row.add_child(rm)
		cat_list.add_child(row)	

func queue_refresh() -> void:
	if _refresh_queued:
		return
	_refresh_queued = true
	refresh.call_deferred()

func refresh() -> void:
	_refresh_queued = false
	var root := EditorInterface.get_edited_scene_root()
	var notes: Array[Node] = []
	if root:
		notes = root.find_children("*", "NoteNode", true, false)
	_rebuild_list(notes)

func _rebuild_list(notes: Array[Node]) -> void:
	for l in [open_list, progress_list, closed_list]:
		if l:
			for child in l.get_children():
				child.queue_free()

	for note in notes:
		var target_list: Container
		match note.noteStatus:
			NoteNode.NoteStatus.OPEN:
				target_list = open_list
			NoteNode.NoteStatus.IN_PROGRESS:
				target_list = progress_list
			NoteNode.NoteStatus.CLOSED:
				target_list = closed_list
			_:
				target_list = open_list
		if target_list:
			target_list.add_child(_make_row(note))

func _make_row(note: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	var label := Label.new()
	label.text = note.name
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var btn := Button.new()
	btn.text = "Focus"
	btn.pressed.connect(focus_on_node.bind(note))
	row.add_child(label)
	row.add_child(btn)
	return row

func _on_button_pressed() -> void:
	focus_on_node("NoteNode")

func _on_remove_category(cat: String) -> void:
	var root := EditorInterface.get_edited_scene_root()
	if root:
		for note in root.find_children("*", "NoteNode", true, false):
			if note.noteCategory == cat:
				note.noteCategory = ""
	NoteCategories.instance().remove(cat)

func focus_on_node(target: Variant) -> void:
	var node: Node = null
	if target is Node:
		node = target
	elif target is String:
		var root := EditorInterface.get_edited_scene_root()
		if root:
			node = root.find_child(target, true, false)
	if node == null:
		push_warning("focus_on_node: couldn't resolve '%s'" % target)
		return

	var selection := EditorInterface.get_selection()
	selection.clear()
	selection.add_node(node)

	var container: Control = EditorInterface.get_editor_viewport_3d(0).get_parent()
	container.get_window().grab_focus()
	container.grab_focus()
	EditorInterface.set_main_screen_editor("3D")

	await get_tree().process_frame

	var center: Vector2 = container.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = center
	motion.global_position = center
	Input.parse_input_event(motion)
	await get_tree().process_frame


	var press := InputEventKey.new()
	press.keycode = KEY_F
	press.physical_keycode = KEY_F
	press.unicode = 102
	press.pressed = true
	Input.parse_input_event(press)

	var release := InputEventKey.new()
	release.keycode = KEY_F
	release.physical_keycode = KEY_F
	release.pressed = false
	Input.parse_input_event(release)
