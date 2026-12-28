
extends Node

var inventory: Dictionary = {}
var chest_inventory: Dictionary = {}

signal inventory_changed()


func add_collectable(collectable_name: String) -> void:
	inventory[collectable_name] = inventory.get(collectable_name, 0) + 1
	inventory_changed.emit()


func add_item(item_name: String, amount: int = 1) -> void:
	if amount <= 0:
		return

	inventory[item_name] = inventory.get(item_name, 0) + amount
	inventory_changed.emit()


func remove_item(item_name: String, amount: int = 1) -> bool:
	if amount <= 0:
		return false

	if not inventory.has(item_name):
		return false

	if inventory[item_name] < amount:
		return false

	inventory[item_name] -= amount

	if inventory[item_name] <= 0:
		inventory.erase(item_name)

	inventory_changed.emit()
	return true


func get_item_count(item_name: String) -> int:
	return inventory.get(item_name, 0)
