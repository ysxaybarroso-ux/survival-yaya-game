extends Control
class_name IngredientBox

var title : String
var icon 

@onready var label: Label = $Label
@onready var texture_rect: TextureRect = $TextureRect

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	label.text = title
	texture_rect.texture = icon

func set_enough(enough:bool)->void:
	if enough:
		modulate = Color.WHITE
	else:
		modulate = Color(1.0, 0.4, 0.4)
