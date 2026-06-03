extends Area2D

@onready var game_manager: Node = %GameManager
@onready var respawn_timer: Timer = Timer.new()

func _ready() -> void:
	# Setup respawn timer (once, doesn't autostart)
	respawn_timer.wait_time = 13
	respawn_timer.one_shot = true
	respawn_timer.timeout.connect(_on_respawn_timer_timeout)
	add_child(respawn_timer)

func _on_body_entered(body: Node2D) -> void:
	if body.name == "CharacterBody2D":
		hide()
		set_deferred("monitoring", false)  # Disable collisions while hidden
		game_manager.dub_jump()
		respawn_timer.start()

func _on_respawn_timer_timeout() -> void:
	show()
	monitoring = true  # Re-enable collisions
