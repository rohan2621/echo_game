extends Node
var inventory:Dictionary=Dictionary()

signal inventory_changed()

func add_collectable(colllectable_name:String)->void:
	inventory.get_or_add(colllectable_name)
	if inventory[colllectable_name]==null:
		inventory[colllectable_name]=1
	else:
		inventory[colllectable_name]+=1
	inventory_changed.emit()
