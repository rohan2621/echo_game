extends Node

var main_scene_path: String = "res://scenes/main_scene.tscn"

var level_scenes: Dictionary = {
	"Level1": "res://scenes/levels/level_1.tscn"
}


func load_main_scene_container() -> void:
	var main_scene = get_tree().root.get_node_or_null("MainScene")

	if main_scene != null:
		return

	var main_scene_instance = load(main_scene_path).instantiate()
	get_tree().root.add_child(main_scene_instance)


func load_level(level_name: String) -> void:

	if not level_scenes.has(level_name):
		print("Level not found: ", level_name)
		return

	load_main_scene_container()

	var level_scene = load(level_scenes[level_name])

	if level_scene == null:
		print("Failed to load level scene!")
		return

	var level_instance = level_scene.instantiate()

	var level_root = get_tree().root.get_node(
        "MainScene/GameRoot/LevelRoot"
	)


	for child in level_root.get_children():
		child.queue_free()

	await get_tree().process_frame


	level_root.add_child(level_instance)

	await get_tree().process_frame


	SaveGameManager.load_game()
