extends Control
class_name Inventory

var inventory_item_scene: PackedScene = preload("res://Inventory/Item/inventory_item.tscn")

@export var rows: int = 6
@export var cols: int = 7
var hovered_slot: InventorySlot = null
@export var inventory_grid : GridContainer

@export var inventory_slot_scene : PackedScene
var slots: Array[InventorySlot]

@export var tooltip : Tooltip

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	inventory_grid.columns = cols
	for i in range(rows * cols):
		var slot = inventory_slot_scene.instantiate()
		slots.append(slot)
		inventory_grid.add_child(slot)
		slot.slot_input.connect(self._on_slot_input)
		slot.slot_hovered.connect(self._on_slot_hovered)
	tooltip.visible = false
	visible = false

func add_item_from_data(item: Item) -> bool:
	var id =  SaveManager.id_of(item)
	print("id", item.data.id)
	var stack = item.to_stack()
	print(stack)
	if stack == null:
		push_warning(" can not found the stack " + id )
		return false
	var ok = InventoryManager.give_data(stack.data, stack.amount, stack.uses_left)
	if ok :
		print(ok)
		SaveManager.picked_items.append(id) 
		item.queue_free()
	return ok 


func _on_slot_input(which: InventorySlot, actions: InventorySlot.InventorySlotAction):
	if not InventoryManager.selected_item:
		if actions == InventorySlot.InventorySlotAction.SELECT:
			InventoryManager.selected_item = which.select_item()
		elif actions == InventorySlot.InventorySlotAction.SPLIT:
			InventoryManager.selected_item = which.split_item()
			
		if InventoryManager.selected_item:
			InventoryManager.selected_origin = which
	else:
		InventoryManager.selected_item = which.deselect_item(InventoryManager.selected_item)
		if not InventoryManager.selected_item:
			InventoryManager.selected_origin = null
func _on_slot_hovered(which: InventorySlot , is_hovering : bool):
	if is_hovering:
		hovered_slot = which
	elif hovered_slot == which:
		hovered_slot = null
	if which.item:
		tooltip.set_text(which.item.stack.data.display_name)
		tooltip.visible = is_hovering
	elif which.hint_item:
		tooltip.set_text(which.hint_item.item_name)
		tooltip.visible = is_hovering

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_inventory"):
		self.visible = !self.visible
		InventoryManager.is_open = visible
		if not visible:
			hovered_slot = null
			if InventoryManager.selected_item and InventoryManager.selected_origin:
				InventoryManager.selected_origin.deselect_item(InventoryManager.selected_item)
				InventoryManager.selected_item = null
				InventoryManager.selected_origin = null
	elif event.is_action_pressed("interact") and visible and hovered_slot != null:
		hovered_slot.use_item()
		get_viewport().set_input_as_handled()

func _process(_delta: float) -> void:
	tooltip.global_position = get_global_mouse_position() + Vector2.ONE * 8
	if InventoryManager.selected_item:
		tooltip.visible = true
		InventoryManager.selected_item.global_position = get_global_mouse_position()



func remove_all(_name: String) -> void:
	for slot in slots:
		if slot.item and slot.item.item_name == _name:
			slot.remove_item()

func clear_inventory() -> void:
	for slot in slots:
		slot.remove_item()
