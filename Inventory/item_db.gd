extends Node

var items : Dictionary ={}
const PATH_FILES = "res://Inventory/Item/tres/"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for file in DirAccess.get_files_at(PATH_FILES): # all the file in the tres file for object
		file = file.trim_suffix(".remap") # remove godot files extension 
		if file.ends_with(".tres"):
			var res = load(PATH_FILES + file) # the tres files
			if res is ItemData:
				if items.has(res.id):
					push_error("error double id"+ res.id)
				items[res.id]= res  #nsert in the dict the tres file like a shaping thing

func get_item(id: String) -> ItemData:
	return items.get(id)
