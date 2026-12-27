class_name SaveDataComponent
extends Node

@export var parent_node: Node2D
@export var save_data_resource: NodeDataResource

func _ready() -> void:
	add_to_group("save_data_component")

	if parent_node == null:
		parent_node = get_parent() as Node2D

func _save_data() -> Resource:
	print("Saving node: ", name)
	print("Parent node: ", parent_node)
	print("Save resource: ", save_data_resource)

	if parent_node == null:
		push_error("Parent node is NULL")
		return null

	if save_data_resource == null:
		push_error("Save data resource is NOT ASSIGNED")
		return null

	save_data_resource._save_data(parent_node)

	print("Resource saved: ", save_data_resource)

	return save_data_resource
