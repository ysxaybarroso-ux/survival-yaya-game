extends Node2D

@onready var shadow: Sprite2D = $shadow
@onready var projectile: Sprite2D = $projectile

const SMOKE_10_scene = preload("uid://ba0slidepu7qh")
var color_name: String = "red"
var smoke_color : Color
const icon: Dictionary = {
	"red": preload("uid://d06w32d0o5kbs"),
	"pink": preload("uid://y7r63wmlhxn2"),
	"purple": preload("uid://c1f6sc7xcgesx"),
	"light_green": preload("uid://ufkvsc74a1h8"),
	"green": preload("uid://ctfn23aitpr7r"),
	"yellow": preload("uid://s1i16cxsh220"),
	"light_blue": preload("uid://cncqjvbdsej1c"),
	"orange": preload("uid://dodjsrpdcjp71"),
}
const GRAVITY := 400.0
var z := 0.0
var z_speed := 0.0
var ground_velocity := Vector2.ZERO
var rotate_speed = 20
@onready var cpu_particles_2d: CPUParticles2D = $projectile/CPUParticles2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	projectile.texture = icon[color_name] 
	cpu_particles_2d.color = smoke_color

func land() -> void:
	var smoke = SMOKE_10_scene.instantiate()
	smoke.color = smoke_color
	get_parent().add_child(smoke)
	smoke.global_position = self.global_position
	self.queue_free()


	
func _physics_process(delta: float) -> void:
	z_speed -= GRAVITY * delta
	z += z_speed * delta
	projectile.position.y = -z
	position += ground_velocity * delta
	
	projectile.rotate(delta * rotate_speed)
	shadow.rotate(delta * rotate_speed)
	
	if z <= 0:
		land()
		return

	
