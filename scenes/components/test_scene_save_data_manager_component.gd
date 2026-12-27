class_name TestSceneSaveDataManagerComponent
extends Node

func _ready() -> void:
	call_deferred("load_last_scene")

func load_last_scene():
	SaveGameManager.load_game()
