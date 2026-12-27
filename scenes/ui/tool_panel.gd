
extends PanelContainer

@onready var tool_axe: Button = $MarginContainer/HBoxContainer/ToolAxe
@onready var tool_tilling: Button = $MarginContainer/HBoxContainer/ToolTilling
@onready var tool_watering_can: Button = $MarginContainer/HBoxContainer/ToolWateringCan
@onready var tool_corn: Button = $MarginContainer/HBoxContainer/ToolCorn
@onready var tool_tomato: Button = $MarginContainer/HBoxContainer/ToolTomato

var selected_style := StyleBoxFlat.new()

func _ready() -> void:
	# Register this UI so Guide.gd can find it.
	add_to_group("tool_ui")

	# Selected button appearance.
	selected_style.bg_color = Color("ffddadff")
	selected_style.border_color = Color("dcb98aff")
	selected_style.set_border_width_all(3)
	selected_style.set_corner_radius_all(6)

	for button in get_tool_buttons():
		button.focus_mode = Control.FOCUS_ALL
		button.add_theme_stylebox_override("focus", selected_style)

	# Lock all tools first.
	disable_locked_tools()

	# Unlock axe immediately when the game starts.
	enable_tool_button(DataTypes.Tools.AxeWood)
func get_tool_buttons() -> Array[Button]:
	return [
		tool_axe,
		tool_tilling,
		tool_watering_can,
		tool_corn,
		tool_tomato
	]


func disable_locked_tools() -> void:
	for button in get_tool_buttons():
		button.disabled = true



func enable_tool_button(tool: int) -> void:
	match tool:
		DataTypes.Tools.AxeWood:
			tool_axe.disabled = false

		DataTypes.Tools.TillGround:
			tool_tilling.disabled = false

		DataTypes.Tools.WaterCrops:
			tool_watering_can.disabled = false

		DataTypes.Tools.PlantCorn:
			tool_corn.disabled = false

		DataTypes.Tools.PlantTomato:
			tool_tomato.disabled = false


func select_tool_button(selected_button: Button) -> void:
	if selected_button.disabled:
		return

	selected_button.grab_focus()


func _on_tool_axe_pressed() -> void:
	ToolManager.select_tool(DataTypes.Tools.AxeWood)
	select_tool_button(tool_axe)


func _on_tool_tilling_pressed() -> void:
	ToolManager.select_tool(DataTypes.Tools.TillGround)
	select_tool_button(tool_tilling)


func _on_tool_watering_can_pressed() -> void:
	ToolManager.select_tool(DataTypes.Tools.WaterCrops)
	select_tool_button(tool_watering_can)


func _on_tool_corn_pressed() -> void:
	ToolManager.select_tool(DataTypes.Tools.PlantCorn)
	select_tool_button(tool_corn)


func _on_tool_tomato_pressed() -> void:
	ToolManager.select_tool(DataTypes.Tools.PlantTomato)
	select_tool_button(tool_tomato)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("release_tool"):
		ToolManager.select_tool(DataTypes.Tools.None)
		get_viewport().gui_release_focus()
