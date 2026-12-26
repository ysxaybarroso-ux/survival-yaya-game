extends Node

var flags : Dictionary = {}
var discovered_recipies: Dictionary[String,CraftRecipe] = {}


signal flag_changed(flag : String , value)

# ================= Dialogue flags ===========================================
func write_flag(flag : String , value) -> void:
	flags[flag] = value
	if flag not in flags or value != flags[flag]:
		flag_changed.emit(flag, value)


func get_flag_status(flag : String, default_status = false): 
	return flags.get(flag, default_status)

func has_flag(flag : String):
	return flag in flags

# send a copy of the game acutal flags state for a save or else
func get_flags_dictionary() -> Dictionary:
	var flags_copy = flags.duplicate() #be carefull to never use list or dict because with duplicate they will use a pointer 
	return flags_copy

# load a save or else by removing all the flag and  Write flag from the given dictionary
func create_flags_dictionary(new_dict: Dictionary) -> void:
	flags = {}
	for flag in new_dict:
		flags[flag] = new_dict[flag]
		flag_changed.emit(flag ,  new_dict[flag])
	for flag in flags:
		flag_changed.emit(flag ,  flags[flag])



# ==================== the recipies discoveered ===========================================

# load a save or else by removing all the known recipe and  Write new recipe from the given dictionary
func create_recepies_dictionary(new_dict : Dictionary[String, CraftRecipe]) -> void:
	discovered_recipies = {}
	for recipe in new_dict:
		discovered_recipies[recipe] = new_dict[recipe]
		
