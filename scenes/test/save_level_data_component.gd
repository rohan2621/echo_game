class_name  SaveLevelDataComponent
extends Node
var level_scene_name:String
var save_game_data_path:String="user://game_data/"
var save_file_name:String="save_%s_game_data.tres"
var game_data_resource:SaveGameDataResource

func _ready() -> void:
	add_to_group("save_level_data_component")
	level_scene_name=get_parent().name

func save_node_data() -> void:
	var nodes = get_tree().get_nodes_in_group("save_data_component")
	game_data_resource = SaveGameDataResource.new()

	print("Found save components: ", nodes.size())

	for node in nodes:
		if node is SaveDataComponent:
			var save_resource = node._save_data()

			if save_resource == null:
				continue

			var save_final_resource = save_resource.duplicate(true)
			game_data_resource.save_data_nodes.append(save_final_resource)

	print("Total saved resources: ", game_data_resource.save_data_nodes.size())
func save_game() -> void:
	if !DirAccess.dir_exists_absolute(save_game_data_path):
		DirAccess.make_dir_absolute(save_game_data_path)

	var level_save_file_name: String = save_file_name % level_scene_name

	save_node_data()


	game_data_resource.inventory = InventoryManager.inventory.duplicate(true)
	game_data_resource.chest_inventory = InventoryManager.chest_inventory.duplicate(true)


	game_data_resource.selected_tool = ToolManager.selected_tool

	game_data_resource.game_time = DayAndNightCycleManager.time
	game_data_resource.game_speed = DayAndNightCycleManager.game_speed
	game_data_resource.current_day = DayAndNightCycleManager.current_day
	game_data_resource.current_minute = DayAndNightCycleManager.current_minute

	
	var result: int = ResourceSaver.save(
		game_data_resource,
		save_game_data_path + level_save_file_name
	)

	print("Save result: ", result)
	print("Save location: ", save_game_data_path + level_save_file_name)
func load_game() -> void:
	var level_save_file_name: String = save_file_name % level_scene_name
	var save_game_path: String = save_game_data_path + level_save_file_name

	if !FileAccess.file_exists(save_game_path):
		print("Save file does not exist!")
		return

	game_data_resource = ResourceLoader.load(save_game_path)

	if game_data_resource == null:
		print("Failed to load save file!")
		return

	InventoryManager.inventory = game_data_resource.inventory.duplicate(true)
	InventoryManager.chest_inventory = game_data_resource.chest_inventory.duplicate(true)
	InventoryManager.inventory_changed.emit()
	ToolManager.select_tool(game_data_resource.selected_tool as DataTypes.Tools)

	DayAndNightCycleManager.time = game_data_resource.game_time
	DayAndNightCycleManager.game_speed = game_data_resource.game_speed
	DayAndNightCycleManager.current_day = game_data_resource.current_day
	DayAndNightCycleManager.current_minute = game_data_resource.current_minute


	var root_node: Window = get_tree().root

	print("TOTAL RESOURCES TO LOAD: ", game_data_resource.save_data_nodes.size())

	for resource in game_data_resource.save_data_nodes:
		print("LOADING RESOURCE: ", resource)

		if resource is NodeDataResource:
			print("RESOURCE TYPE: NodeDataResource")
			print("SAVED NODE PATH: ", resource.node_path)
			print("IS CROP: ", resource.is_crop)

			resource._load_data(root_node)
		else:
			print("INVALID RESOURCE TYPE!")
