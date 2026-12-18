extends Node

var flags : Dictionary = {}

signal flag_changed(flag : String , value)

func write_flag(flag : String , value) -> void:
	flags[flag] = value
	if flag not in flags or value != flags[flag]:
		flag_changed.emit(flag, value)

func get_flag_status(flag : String, default_status = false): 
	return flags.get(flag, default_status)

func has_flag(flag : String):
	return flag in flags

func get_flags_dictionary() -> Dictionary:
	var flags_copy = flags.duplicate() #be carefull to never use list or dict because with duplicate they will use a pointer 
	return flags_copy

func create_flags_dictionary(new_dict: Dictionary) -> void:
	flags = {}
	for flag in new_dict:
		flags[flag] = new_dict[flag]
		flag_changed.emit(flag ,  new_dict[flag])
	for flag in flags:
		flag_changed.emit(flag ,  flags[flag])
