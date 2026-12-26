extends Resource
class_name CraftRecipe

@export var id : String
@export var ingredients : Array[CraftIngredient] 
@export var description : String = ""
@export var result : ItemData
@export var result_amount : int =1 
