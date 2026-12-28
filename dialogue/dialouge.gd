
extends Control

signal dialogue_finished

@export_file("*.json") var d_file: String = "res://dialogue/worker_dialouge.json"

var dialouge: Array = []
var current_dialouge_id: int = 0

@onready var text_label: RichTextLabel = $NinePatchRect/Text


func _ready() -> void:
	hide()


func start_dialogue() -> void:
	dialouge = load_dialouge()
	current_dialouge_id = 0

	if dialouge.is_empty():
		push_error("No dialogue loaded!")
		return

	show()
	show_dialogue()
	print("Dialogue opened!")


func load_dialouge() -> Array:
	var path = d_file

	if path.is_empty():
		path = "res://dialogue/worker_dialouge.json"

	if not FileAccess.file_exists(path):
		push_error("Dialogue file not found: " + path)
		return []

	var file = FileAccess.open(path, FileAccess.READ)

	if file == null:
		push_error("Failed to open dialogue file!")
		return []

	var json_text = file.get_as_text()
	file.close()

	var parsed_data = JSON.parse_string(json_text)

	if parsed_data == null or typeof(parsed_data) != TYPE_ARRAY:
		push_error("Invalid JSON file!")
		return []

	return parsed_data


func show_dialogue() -> void:
	text_label.text = dialouge[current_dialouge_id]["text"]


func next_dialogue() -> void:
	current_dialouge_id += 1

	if current_dialouge_id < dialouge.size():
		show_dialogue()
	else:
		hide()
		dialogue_finished.emit()
		print("Dialogue finished!")


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed("ui_accept") or event.is_action_pressed("hit")) and not event.is_echo():
		next_dialogue()
		get_viewport().set_input_as_handled()
