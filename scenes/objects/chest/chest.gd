
extends Node2D

@onready var interactable_component: InteractableComponent = $InteractableComponent
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var interactable_label_component: Control = $InteractableLabelComponent

var in_range: bool = false
var is_chest_open: bool = false

var canvas_layer: CanvasLayer
var panel: PanelContainer
var content: VBoxContainer


func _ready() -> void:
	interactable_component.interactable_activated.connect(on_interactable_activated)
	interactable_component.interactable_deactivated.connect(on_interactable_deactivated)

	interactable_label_component.hide()

	create_storage_ui()
	animated_sprite_2d.play("chest_close")



func on_interactable_activated() -> void:
	print("CHEST: Player entered range")

	in_range = true
	interactable_label_component.show()


func on_interactable_deactivated() -> void:
	print("CHEST: Player left range")

	in_range = false
	interactable_label_component.hide()

	close_chest()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("show_dialouge") and not event.is_echo():
		print("CHEST E PRESSED | In range: ", in_range)

		if not in_range:
			return

		if is_chest_open:
			close_chest()
		else:
			open_chest()


func create_storage_ui() -> void:
	canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 10
	add_child(canvas_layer)

	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-170, -180)
	panel.custom_minimum_size = Vector2(340, 360)

	panel.mouse_filter = Control.MOUSE_FILTER_STOP

	canvas_layer.add_child(panel)

	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", 10)
	content.mouse_filter = Control.MOUSE_FILTER_PASS

	panel.add_child(content)

	panel.hide()


func clear_content() -> void:
	for child in content.get_children():
		content.remove_child(child)
		child.queue_free()


func add_title(title_text: String) -> void:
	var title = Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	content.add_child(title)


func add_button(button_text: String, callback: Callable) -> void:
	var button = Button.new()
	button.text = button_text
	button.custom_minimum_size = Vector2(280, 42)

	button.mouse_filter = Control.MOUSE_FILTER_STOP

	button.pressed.connect(func():
		print("BUTTON PRESSED: ", button_text)
		callback.call()
	)

	content.add_child(button)


func open_chest() -> void:
	if is_chest_open:
		return

	print("CHEST OPENING")

	is_chest_open = true

	interactable_label_component.hide()
	animated_sprite_2d.play("chest_open")

	panel.show()
	show_main_menu()


func close_chest() -> void:
	if not is_chest_open:
		return

	is_chest_open = false

	animated_sprite_2d.play("chest_close")
	panel.hide()

	if in_range:
		interactable_label_component.show()


func show_main_menu() -> void:
	clear_content()

	add_title("SHARED STORAGE CHEST")

	add_button("Put Something", show_deposit_items)
	add_button("Get Something", show_withdraw_items)
	add_button("Close", close_chest)



func show_deposit_items() -> void:
	clear_content()

	add_title("PUT SOMETHING")

	if InventoryManager.inventory.is_empty():
		add_button("Your inventory is empty", show_main_menu)
		add_button("Back", show_main_menu)
		return

	for item_name in InventoryManager.inventory.keys():
		var item_count: int = InventoryManager.inventory[item_name]

		add_button(
			str(item_name, "  x", item_count),
			func(): deposit_item(item_name)
		)

	add_button("Back", show_main_menu)


func deposit_item(item_name: String) -> void:
	if not InventoryManager.remove_item(item_name, 1):
		return

	InventoryManager.chest_inventory[item_name] = \
		InventoryManager.chest_inventory.get(item_name, 0) + 1

	print("Deposited: ", item_name)

	show_deposit_items()




func show_withdraw_items() -> void:
	clear_content()

	add_title("GET SOMETHING")

	if InventoryManager.chest_inventory.is_empty():
		add_button("Chest is empty", show_main_menu)
		add_button("Back", show_main_menu)
		return

	for item_name in InventoryManager.chest_inventory.keys():
		var item_count: int = InventoryManager.chest_inventory[item_name]

		add_button(
			str(item_name, "  x", item_count),
			func(): withdraw_item(item_name)
		)

	add_button("Back", show_main_menu)


func withdraw_item(item_name: String) -> void:
	if not InventoryManager.chest_inventory.has(item_name):
		return

	if InventoryManager.chest_inventory[item_name] <= 0:
		return

	InventoryManager.chest_inventory[item_name] -= 1

	if InventoryManager.chest_inventory[item_name] <= 0:
		InventoryManager.chest_inventory.erase(item_name)

	InventoryManager.add_item(item_name, 1)

	print("Withdrawn: ", item_name)

	show_withdraw_items()
