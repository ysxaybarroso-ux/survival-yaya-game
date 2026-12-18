extends Control
class_name InventoryItem


@export var texture_use : ProgressBar
@export var sprite: Sprite2D
@export var label: Label
var stack: ItemStack = null

var fill_style :StyleBoxFlat

func setup(_stack : ItemStack) -> void:
	stack = _stack
	refresh()
func _ready() -> void:
	self.fill_style = StyleBoxFlat.new()
	self.texture_use.add_theme_stylebox_override("fill", fill_style)
	refresh()


func refresh() -> void:
	if self.stack == null:
		return
	if not is_node_ready():
		return
	self.texture_use.max_value = self.stack.data.max_use
	self.texture_use.value = self.stack.uses_left
	
	self.sprite.texture = self.stack.data.icon
	self.set_sprite_size_to(sprite, Vector2(42, 42))
	
	self.label.text = str(self.stack.amount) 
	self.label.visible = stack.data.stack_size > 1
	
	var ratio = float(self.stack.uses_left) / self.stack.data.max_use if self.stack.data.max_use >0 else 0.0
	fill_style.bg_color = Color.RED.lerp(Color.GREEN, ratio)
	texture_use.visible = self.stack.data.type == "Equipment" and self.stack.data.max_use > 0


func set_sprite_size_to(target: Sprite2D, size: Vector2):
	if target.texture == null:
		return
	var texture_size = target.texture.get_size()
	if texture_size.x == 0 or texture_size.y == 0:
		return
	target.scale = Vector2(size.x / texture_size.x, size.y / texture_size.y)



func fade():
	self.sprite.modulate = Color(1, 1, 1, 0.4)
	self.label.modulate = Color(1, 1, 1, 0.4)
