extends Control
@onready var label: Label = $TextureButton/Label

signal selected(title)
var title: String 

func _ready() -> void:
	label.text = title


func _on_texture_button_pressed() -> void:
	selected.emit(title)
