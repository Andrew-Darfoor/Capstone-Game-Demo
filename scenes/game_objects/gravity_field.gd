extends Area2D

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

func _draw():
	draw_rect($CollisionShape2D.shape.get_rect(), $CollisionShape2D.debug_color)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.reverse_gravity(true)
	


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.reverse_gravity(false)
	
