extends StaticBody2D
class_name PnjFixed
@onready var dialogue_bubble: Control = $Dialogue_Bubble
@onready var label: RichTextLabel = $Dialogue_Bubble/TextureRect/RichTextLabel
@export var dialogue_resource: DialogueResource
var tween : Tween
var line :DialogueLine
var reponse_waiting = false
const ZONE_LINES := 3
signal need_choice(choices : Array)
signal dialogue_end()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	dialogue_bubble.visible = false



func start_dialogue():
	line_load("start")

func _on_chosen(next_id: String) -> void:
	line_load(next_id)

func line_load(id)-> void:
	line = await DialogueManager.get_next_dialogue_line(dialogue_resource, id)

	if line == null:
		end_dialogue() 
		return

	show_dialogue(line)
	
func show_dialogue(node : DialogueLine):
	label.scroll_to_line(0)
	dialogue_bubble.visible = true
	reponse_waiting =  false 
	label.text = node.text
	label.visible_characters = 0
	var total = label.get_total_character_count()
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_method(_type_step , 0, total ,total * 0.05) # the calcul make that the letter duration is the same no mater the line lenght 

func _type_step(n: int) -> void:
	
	label.visible_characters = n
	var current = label.get_character_line(max(n - 1, 0))
	var first = max(current - ZONE_LINES + 1, 0)
	label.scroll_to_line(first)

	
func advance():
	if line == null or reponse_waiting: return
	if tween:
		tween.kill()
	var done = label.visible_characters == -1 or label.visible_characters >= label.get_total_character_count()
	label.visible_characters= -1
	label.scroll_to_line(label.get_line_count() - 1)
	if !line.responses.is_empty():
		reponse_waiting = true
		need_choice.emit(line.responses)
	elif done:
		line_load(line.next_id)

func end_dialogue():
	dialogue_end.emit()
	reponse_waiting = false
	dialogue_bubble.visible = false
	line= null
