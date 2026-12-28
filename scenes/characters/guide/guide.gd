
extends Node2D

@onready var interactable_component = $InteractableComponent
@onready var interactable_label_component = $InteractableLabelComponent
@onready var dialogue = $Dialouge

var in_range: bool = false
var dialogue_active: bool = false
var waiting_for_g: bool = false
var tools_given: bool = false

const SAVE_PATH = "user://tool_unlock.save"


func _ready() -> void:

	interactable_component.interactable_activated.connect(on_interactable_activated)
	interactable_component.interactable_deactivated.connect(on_interactable_deactivated)

	dialogue.dialogue_finished.connect(on_dialogue_finished)

	interactable_label_component.hide()
	dialogue.hide()

	# Load previously saved unlock status.
	var config = ConfigFile.new()
	var error = config.load(SAVE_PATH)

	if error == OK:
		tools_given = config.get_value("progress", "tools_given", false)

	# Automatically unlock tools if already unlocked.
	if tools_given:
		unlock_tool_buttons()

	print("Guide loaded successfully!")


func on_interactable_activated() -> void:
	in_range = true
	interactable_label_component.show()

	print("Player entered NPC range")


func on_interactable_deactivated() -> void:
	in_range = false
	interactable_label_component.hide()

	print("Player left NPC range")


func _input(event: InputEvent) -> void:

	# Press E to start dialogue.
	if event.is_action_pressed("show_dialouge") and not event.is_echo():

		if in_range and not dialogue_active and not waiting_for_g and not tools_given:

			dialogue_active = true
			dialogue.start_dialogue()

			print("Dialogue started!")

			get_viewport().set_input_as_handled()


	# Press G to unlock farming tools.
	if event.is_action_pressed("unlock_inventory") and not event.is_echo():

		if waiting_for_g:
			unlock_inventory()
			get_viewport().set_input_as_handled()


func on_dialogue_finished() -> void:

	dialogue_active = false
	waiting_for_g = true

	print("Dialogue finished! Press G to unlock tools.")


func unlock_tool_buttons() -> void:

	# Find the Tool UI.
	var tool_ui = get_tree().get_first_node_in_group("tool_ui")

	if tool_ui == null:
		push_error("Tool UI not found! Check the tool_ui group.")
		return

	# Unlock the five farming tools.
	tool_ui.enable_tool_button(DataTypes.Tools.AxeWood)
	tool_ui.enable_tool_button(DataTypes.Tools.TillGround)
	tool_ui.enable_tool_button(DataTypes.Tools.WaterCrops)
	tool_ui.enable_tool_button(DataTypes.Tools.PlantCorn)
	tool_ui.enable_tool_button(DataTypes.Tools.PlantTomato)


func unlock_inventory() -> void:

	if tools_given:
		return

	unlock_tool_buttons()

	tools_given = true
	waiting_for_g = false

	# Save permanent unlock status.
	var config = ConfigFile.new()
	config.set_value("progress", "tools_given", true)

	var error = config.save(SAVE_PATH)

	if error != OK:
		push_error("Failed to save tool unlock status!")

	print("Inventory unlocked permanently!")
