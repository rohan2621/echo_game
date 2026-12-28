extends Node


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("save_game"):
		save_game()

func save_game() -> void:
	var found_node = get_tree().get_first_node_in_group("save_level_data_component")

	print("FOUND NODE: ", found_node)

	if found_node != null:
		print("ATTACHED SCRIPT: ", found_node.get_script())
		print("NODE GROUPS: ", found_node.get_groups())

	if found_node is SaveLevelDataComponent:
		found_node.save_game()
	else:
		print("ERROR: Found node is not SaveLevelDataComponent!")
func load_game()->void:
	var save_level_data_component:SaveLevelDataComponent=get_tree().get_first_node_in_group("save_level_data_component")
	if save_level_data_component !=null:
		save_level_data_component.load_game()
	
