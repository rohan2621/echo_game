
class_name NodeDataResource
extends Resource

@export var global_position: Vector2
@export var node_path: NodePath
@export var parent_node_path: NodePath

# Crop data
@export var is_crop: bool = false
@export var crop_scene_path: String = ""
@export var growth_state: int = 0
@export var is_watered: bool = false
@export var starting_day: int = 0
@export var crop_current_day: int = 0


func _save_data(node: Node2D) -> void:

	global_position = node.global_position
	node_path = node.get_path()

	var parent_node = node.get_parent()

	if parent_node != null:
		parent_node_path = parent_node.get_path()

	var grow_component = node.get_node_or_null("GrowCycleComponent")

	if grow_component != null:

		is_crop = true
		crop_scene_path = node.scene_file_path

		growth_state = grow_component.current_growth_state
		is_watered = grow_component.is_watered
		starting_day = grow_component.starting_day
		crop_current_day = grow_component.current_day


func _load_data(window: Window) -> void:

	

	
	var node = window.get_node_or_null(node_path)

	
	
	if node == null and is_crop:

		print("CROP DOES NOT EXIST. RECREATING...")

		if crop_scene_path.is_empty():
			push_error("Crop scene path is missing!")
			return

		var crop_scene: PackedScene = load(crop_scene_path)

		if crop_scene == null:
			push_error("Could not load crop scene: " + crop_scene_path)
			return

		var parent_node = window.get_node_or_null(parent_node_path)

		print("PARENT FOUND: ", parent_node)

		if parent_node == null:
			push_error("CropFields parent node not found!")
			return

		node = crop_scene.instantiate()
		parent_node.add_child(node)

		print("NEW CROP CREATED: ", node.name)

	
	if node == null:
		print("NODE NOT FOUND. SKIPPING RESTORE.")
		return


	if node is Node2D:
		node.global_position = global_position

	
	if is_crop:

		var grow_component = node.get_node_or_null("GrowCycleComponent")

		if grow_component == null:
			push_error("GrowCycleComponent not found in crop: " + node.name)
			return

		grow_component.current_growth_state = growth_state
		grow_component.is_watered = is_watered
		grow_component.starting_day = starting_day
		grow_component.current_day = crop_current_day

		
