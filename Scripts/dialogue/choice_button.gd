extends TextureButton
@onready var label: Label = $Label

func setup(text: String) -> void:
	label.text = text
	
