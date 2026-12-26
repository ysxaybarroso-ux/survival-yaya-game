extends CanvasLayer

@onready var inventory: Inventory = $Inventory 
@onready var hotbar_grid: GridContainer = $HotBar/CenterContainer/GridContainer
var is_open := false
@warning_ignore("unused_signal")
signal item_used(effect: String, amount: int) 
@warning_ignore("unused_signal")
signal equipment_used(data : ItemData)
var equipped_slot: int = -1
var selected_item = null 
var selected_origin: InventorySlot = null
@warning_ignore("unused_signal")
signal equipped_changed(slot: int)

func _ready() -> void:
	inventory.visible = false

# give an id and amount and it will remove the exat amount given of the item coresponding to the id and return if allright else false
func take_item(id : String , amount: int) -> bool:
	var remaning = amount
	for slot in get_all_slots():
		if slot.item and slot.item.stack.data.id == id:
			var retire = min(remaning , slot.item.stack.amount)
			slot.item.stack.amount -= retire
			if slot.item.stack.amount <= 0:
				slot.remove_item()
			else:
				slot.update_slot()
			remaning -= retire
			if remaning == 0:
				break
	return remaning == 0 


func remove_all(item_name: String) -> void:
	inventory.remove_all(item_name)

func clear_inventory() -> void:
	inventory.clear_inventory()

func use_equipped() -> void:
	if equipped_slot < 0 or equipped_slot > 5:
		return 
	var slot = hotbar_grid.get_child(equipped_slot)
	if slot is not InventorySlot:
		return
	slot.use_item()
	
	
	
# call the save for inventory and hotbar
func get_save_data() -> Array:
	var out = []
	for i in inventory.slots.size():
		_save_slot(out, "Inventory",i , inventory.slots[i])
	for i in hotbar_grid.get_child_count():
		var s =  hotbar_grid.get_child(i)
		if s is InventorySlot:
			_save_slot(out, "Hotbar", i, s)
	return out
	
#save the InventorySlot type
func _save_slot(out : Array, container : String, index: int, slot: InventorySlot) -> void:
	if slot.item == null:
		return
	out.append({
		"container": container,
		"slot": index,
		"id": slot.item.stack.data.id,
		"amount": slot.item.stack.amount,
		"uses_left": slot.item.stack.uses_left
	})

#load a save and earase actual slot to remplace by the ones mentioned in the entries
func load_save_data(entries : Array) ->void:
	#remove stuff before add the old ones
	for s in inventory.slots:
		if s.item :
			s.remove_item()
	for s in hotbar_grid.get_children():   
		if s is InventorySlot and s.item:
			s.remove_item()
			
	#  loop for each entrie that create each item
	for e in entries:
		var data = ItemDB.get_item(e["id"])
		if data == null:
			push_warning("unknow object" + str(e["id"]))
			continue
		var slot
		if e["container"] == "Inventory":
			slot = inventory.slots[int(e["slot"])] 
		else:
			slot = hotbar_grid.get_child(int(e["slot"]))
		var item : InventoryItem = inventory.inventory_item_scene.instantiate()
		var stack = ItemStack.new(data, int(e["amount"]))
		stack.uses_left = int(e.get("uses_left", data.max_use))
		item.setup(stack)
		slot.item = item
		slot.update_slot()

#TODO i have to  MAKE ALSO THE HOT BAR FOR THE FUTURE 

# if it give 30 apple but the stack size is 6 calculate if we got the place for it or how much can we stock 
func free_space(id : String) -> int:
	var space := 0
	var item = ItemDB.get_item(id)
	if item == null:
		print("no id item")
		return space
	for slot in get_all_slots():
		if slot.is_empty() and (!slot.hint_item or slot.hint_item.stack.data.id == item.id  ):
			space += item.stack_size
		elif slot.item and slot.item.stack.data.id == item.id:
			space += max(0,item.stack_size -slot.item.stack.amount)
	 
	return space
	
	
# add item use the object give item only need the id as a string and amount to attribute the item to something
func give_item(id :String , amount : int) -> bool:
	var data = ItemDB.get_item(id)
	if data == null:
		push_warning(" unknow object " + id)
		return false
	return give_data(data, amount)


 # screach a place to put the amount or the max it can on it and when found return how much it succed to put in a slot
func put_in_slot( amount : int , data: ItemData, uses_left := -1)-> int:
	for slot in get_all_slots():
		if slot.item   and slot.item.stack.data.display_name == data.display_name:
			var slot_amount = min(amount, data.stack_size -slot.item.stack.amount )
			if slot_amount >0:
				slot.item.stack.amount += slot_amount
				slot.update_slot()
				return slot_amount
	for slot in get_all_slots():
		if slot.is_empty() and ( !slot.hint_item or slot.hint_item.stack.data.id == data.id):
			var slot_amount = min(amount , data.stack_size)
			var item : InventoryItem = inventory.inventory_item_scene.instantiate()
			var stack = ItemStack.new(data, slot_amount )
			if uses_left >= 0:
				stack.uses_left = uses_left
			item.setup(stack)
			slot.item = item
			slot.update_slot()
			return slot_amount
	return 0


func give_data(data: ItemData, amount: int, uses_left := -1) -> bool:
	if amount <= 0:
		return false
	if free_space(data.id) < amount:
		print("not enough space")
		return false
	while amount > 0:
		var loop_result = put_in_slot(amount , data, uses_left)
		amount -= loop_result
		if loop_result == 0:
			return false
	return true



func get_all_slots() -> Array[InventorySlot]:
	var slots : Array[InventorySlot] = []
	for slot in hotbar_grid.get_children():
		if slot is InventorySlot:
			slots.append(slot)
	for slot in inventory.slots:
		if slot is InventorySlot:
			slots.append(slot)
	return slots

func count_item(id) -> int:
	var amount :=0
	for slot in  get_all_slots():
		if slot.item and slot.item.stack.data.id == id:
			amount += slot.item.stack.amount
	return amount
