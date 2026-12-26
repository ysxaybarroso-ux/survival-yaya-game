extends Control
class_name PlayerCraftUi
@onready var player_inventory: CanvasLayer = $PlayerInventory
@onready var craft_ui: CanvasLayer = $CraftUi
@onready var recipes_categories_container: HBoxContainer = $CraftUi/CenterContainer/CraftContainer/CraftRecipeContainer/RecipesCategoriesContainer
@onready var recipies_list_container: VBoxContainer = $CraftUi/CenterContainer/CraftContainer/CraftRecipeContainer/RecipiesListContainer
@onready var ingredient_container: VBoxContainer = $CraftUi/CenterContainer/CraftContainer/UpperLevel/IngredientContainer
@onready var result_icon: TextureRect = $CraftUi/CenterContainer/CraftContainer/UpperLevel/ResultContainer/ResultIcon
@onready var title: Label = $CraftUi/CenterContainer/CraftContainer/UpperLevel/ResultContainer/ResultDescription/Title
@onready var description: Label = $CraftUi/CenterContainer/CraftContainer/UpperLevel/ResultContainer/ResultDescription/Description

const category_box_scene= preload("uid://htvn5l722yb5")
const ingredient_box_scene = preload("uid://byhg7i1at2xqd")
const recipies_box_scene = preload("uid://1gyemr7u1ck1")

var actual_recipe 
var category_state = "Aids"
var category_list : Array = ["Aids","Foods", "Equipments", "Materials", "Throwable"]

func compact_Ui() -> void:
	player_inventory.scale.x = 0.45
	player_inventory.offset.x = 48.0
	player_inventory.scale.y = 0.95
	player_inventory.offset.y = 27.0

func _ready() -> void:
	compact_Ui()
	
	self.visible = false
	for category in category_list:  # load all the categories in the container
		var category_box = category_box_scene.instantiate()
		category_box.title = category
		recipes_categories_container.add_child(category_box)
		category_box.selected.connect(_on_category_changed)
	refresh_recipe_list()


func  refresh_recipe_list() -> void:
	for r in recipies_list_container.get_children():
		r.queue_free()
	for recipe in GameState.discovered_recipies.get(category_state, []):
		var box_recipe = recipies_box_scene.instantiate()
		box_recipe.title = recipe.id
		box_recipe.description = recipe.description
		box_recipe.recipe = recipe 
		recipies_list_container.add_child(box_recipe)
		box_recipe.chosen.connect(_on_recipe_selected)
		

func _on_category_changed(new_category : String) -> void:
	category_state = new_category
	refresh_recipe_list()

func _on_recipe_selected(recipe: CraftRecipe) -> void:
	actual_recipe = recipe
	refresh_ingredient_list(recipe)
	refresh_result(recipe)


func refresh_result(recipe)-> void:
	result_icon.texture = recipe.result.icon
	title.text = recipe.result.display_name
	description.text = recipe.description
	
func refresh_ingredient_list(recipe :CraftRecipe) -> void:
	for i in ingredient_container.get_children():
		i.queue_free()
	for ingredient in recipe.ingredients:
		var box_ingredient = ingredient_box_scene.instantiate()
		box_ingredient.title = ingredient.item.display_name
		box_ingredient.icon = ingredient.item.icon
		ingredient_container.add_child(box_ingredient)
		var enough : bool = InventoryManager.count_item(ingredient.item.id)
		box_ingredient.set_enough(enough)


func _on_button_pressed() -> void:
	if can_craft(actual_recipe):
		var given = InventoryManager.give_data(actual_recipe.result, actual_recipe.result_amount)
		if given:
			for ingredient in actual_recipe.ingredients:
				InventoryManager.take_item(ingredient.item.id , ingredient.amount)
	refresh_ingredient_list(actual_recipe)


func can_craft(recipe) -> bool:
	for ingredient in recipe.ingredients:
		if InventoryManager.count_item(ingredient.item.id) < ingredient.amount:
			return false
	return true
	
