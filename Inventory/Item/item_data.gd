extends Resource
class_name ItemData

@export var id: String = ""            # identifiant unique, ex: "taser"
@export var display_name: String = ""
@export var icon: Texture2D
@export var hand_icon: Texture2D
@export var use_anim : String = ""
@export var needs_draw: bool = false
@export var punch_force :  int = 0
@export var combo_length: int = 1
@export var smoke_color: Color 
@export var color_name : String
@export_enum("katana") var anim_name : String = ""
@export var stack_size: int = 1        # 1 = non empilable (remplace is_stackable)
@export_enum("Aids","Food", "Equipment","Materials" , "Throwable") var type: String = "Food"
@export_enum("Thirst", "Hunger", "Stun","none","fireworks","sword", "smoke") var effect: String = ""
@export var effect_amount: int = 0
@export_enum("none", "2_hand_sword", "1_hand_sword", "2_hand_gun", "1_hand_gun", "launcher", "knife", "grenade") var weapon_type: String = "none"
@export var max_use: int = 0           # 0 = pas de durabilité
