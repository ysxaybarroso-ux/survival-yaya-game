extends CanvasLayer
var button_choice_scene = preload("uid://ooja7v1grlth")
@onready var choice_bar: Control = $choice_bar
@onready var v_box_container: VBoxContainer = $choice_bar/VBoxContainer

signal chosen(next_id: String)

func _ready() -> void:
	visible = false
#show the different choise tothe player and if there is old one remove them
func show_choices(choices : Array) -> void:
	if choices == null:
		return 
	for c in v_box_container.get_children():
		c.queue_free()
	
	for choice in choices:
		if not choice.is_allowed:
			continue
		var b = button_choice_scene.instantiate()
		v_box_container.add_child(b) # add child before the b.setup because the label would be null
		b.setup(choice.text)
		b.pressed.connect(_on_pressed.bind(choice.next_id))
	visible = true # in case we never know ist can be hidden
		

func _on_pressed(next_id : String):
	visible = false
	chosen.emit(next_id)
