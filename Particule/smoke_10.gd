extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_smoke_raduis_body_entered(body: Node2D) -> void:
	if body is Player:
		body.invisible += 1


func _on_smoke_raduis_body_exited(body: Node2D) -> void:
	if body is Player:
		body.invisible -= 1
