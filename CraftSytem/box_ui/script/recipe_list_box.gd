extends Control
class_name recipe_box

@onready var title_label: Label = $TextureButton/VBoxContainer/title
@onready var description_label: Label = $TextureButton/VBoxContainer/description

signal chosen(recipe)
var title : String
var description : String
var recipe : CraftRecipe

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	title_label.text = title
	description_label.text = description


func _on_texture_button_pressed() -> void:
	chosen.emit(recipe)
