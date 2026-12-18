extends Control
class_name InventorySlot

@export var inventory_item_scene :PackedScene = preload("res://Inventory/Item/inventory_item.tscn")

@export var item : InventoryItem
@export var hint_item : InventoryItem = null 

enum InventorySlotAction{
	SPLIT, SELECT, 
	}
	
signal slot_input(which: InventorySlot ,action: InventorySlotAction)
signal slot_hovered(which: InventorySlot , is_hovering: bool)

#TODO the un fade when the item is repare or any way else it found back use left > 0
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("inventory_slots")


func is_respecting_hint(new_item: InventoryItem, in_amount_as_well: bool = true) -> bool:
	if not hint_item:
		return true
	if in_amount_as_well:
		return (
			new_item.stack.data.display_name == self.hint_item.stack.data.display_name
			and new_item.stack.amount >= self.hint_item.stack.amount
		)
	else:
		return new_item.stack.data.display_name == self.hint_item.stack.data.display_name


# Sets hint item
func set_item_hint(new_item_hint: InventoryItem):
	if self.hint_item:
		self.hint_item.free()
	self.hint_item = new_item_hint
	self.add_child(new_item_hint)
	update_slot()


# Deletes hint item
func clear_item_hint():
	if self.hint_item:
		self.hint_item.free()
	self.hint_item = null
	update_slot()



# Removes item from slot
func remove_item():
	self.remove_child(item)
	item.free()
	item = null
	update_slot()
	InventoryManager.equipped_changed.emit(InventoryManager.equipped_slot)
	
	
func _on_texture_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			slot_input.emit(self, InventorySlotAction.SELECT)
		if event.button_index == MOUSE_BUTTON_RIGHT:
			slot_input.emit(self, InventorySlotAction.SPLIT)



func _on_texture_button_mouse_entered() -> void:
	slot_hovered.emit(self, true)


func _on_texture_button_mouse_exited() -> void:
	slot_hovered.emit(self, false)
	
func select_item() -> InventoryItem:
	var inventory = self.get_parent().get_parent() # the inv root
	var tmp_item = self.item
	if tmp_item:
		tmp_item.reparent(inventory) 
		self.item = null
		tmp_item.z_index = 128
		InventoryManager.equipped_changed.emit(InventoryManager.equipped_slot)
	return tmp_item
	
func deselect_item(new_item: InventoryItem) -> InventoryItem:
	if not is_respecting_hint(new_item):
		return new_item
	var inventory = self.get_parent().get_parent() # the inv (root)
	if self.is_empty():
		new_item.reparent(self)
		self.item = new_item
		self.item.z_index = 64 
		InventoryManager.equipped_changed.emit(InventoryManager.equipped_slot)
		return null
	else : 
		if has_same_item(new_item):
			self.item.stack.amount += new_item.stack.amount
			new_item.free()
			InventoryManager.equipped_changed.emit(InventoryManager.equipped_slot)
			return null
		else:
			new_item.reparent(self)
			self.item.reparent(inventory)
			var tmp_item = self.item
			self.item = new_item
			new_item.z_index = 64
			tmp_item.z_index = 128
			InventoryManager.equipped_changed.emit(InventoryManager.equipped_slot)
			return tmp_item

func split_item() -> InventoryItem:
	if self.is_empty():
		return null
	var inventory = self.get_parent().get_parent() 
	if self.item.stack.amount > 1:
		@warning_ignore("integer_division")
		var half = self.item.stack.amount / 2
		self.item.stack.amount -= half
		var new_stack_data = self.item.stack.data
		var new_item :InventoryItem = inventory_item_scene.instantiate()
		var new_stack = ItemStack.new(new_stack_data, half)
		new_item.setup(new_stack)
		self.item.refresh()
		inventory.add_child(new_item)
		new_item.z_index = 128
		return new_item 
	elif self.item.stack.amount:
		return self.select_item()
	return null

func use_item() -> void:
	if is_empty():
		return
	if item.stack.data.type == "Consumable":
		InventoryManager.item_used.emit(item.stack.data.effect, item.stack.data.effect_amount)
		item.stack.amount -= 1
		if item.stack.amount <= 0:
			remove_item()
	elif item.stack.data.type == "Equipment":
		var useable = item.stack.uses_left >  0#to be sure the usability the object is not broken
		if useable:
			InventoryManager.equipment_used.emit(item.stack.data.display_name ,item.stack.data.effect, item.stack.data.effect_amount, item.stack.data.punch_force )
			item.stack.uses_left -=1
			item.refresh()
			if item.stack.uses_left <= 0:
				item.fade()
		elif item.stack.data.max_use ==0:
			InventoryManager.equipment_used.emit(item.stack.data.display_name ,item.stack.data.effect, item.stack.data.effect_amount, item.stack.data.punch_force )
				

# Is slot empty (has no item)
func is_empty():
	return self.item == null




# Has same kind of item? (same name)
func has_same_item(_item: InventoryItem):
	return _item.stack.data.id == self.item.stack.data.id



func update_slot():
	if item:
		if not self.get_children().has(item):
			add_child(item)
		item.refresh()
			#item.label.text = str(item.amount) + " - " + str(item.name)
			#If amount is 0, make it semi-transparent
		if item.stack.amount < 1:
			item.fade()
	if hint_item:
		if not self.get_children().has(hint_item):
			add_child(hint_item)
		hint_item.fade() # Visually look faded
