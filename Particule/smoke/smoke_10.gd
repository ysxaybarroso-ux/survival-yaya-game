extends Node2D
@export var color : Color
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cpu_particles_2d.color = color
	




func _on_smoke_raduis_body_entered(body: Node2D) -> void:
	if body is Player:
		body.invisible += 1


func _on_smoke_raduis_body_exited(body: Node2D) -> void:
	if body is Player:
		body.invisible -= 1
