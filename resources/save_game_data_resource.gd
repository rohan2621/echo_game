class_name SaveGameDataResource
extends Resource

@export var save_data_nodes: Array[NodeDataResource] = []


@export var inventory: Dictionary = {}
@export var chest_inventory: Dictionary = {}


@export var selected_tool: int = 0


@export var game_time: float = 0.0
@export var game_speed: float = 5.0
@export var current_day: int = 0
@export var current_minute: int = -1
