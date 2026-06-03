extends CharacterBody2D

# Constants for movement and jumping
const SPEED = 400.0
const JUMP_VELOCITY = -600.0
var Jump_count = 0
@export var shoot_point:  Marker2D

var last_facing_dir := 1 # +1 = right, -1 = left
# Invincibility properties
var is_invincible: bool = false
var is_ready: bool = false
@export var invincibility_timer := 1.0 # seconds

# Flashing effect properties
@export var flash_color: Color = Color(1, 0, 0)  # Red flash
@export var flash_duration := 0.1
@export var particle: PackedScene

# References
@onready var sprite_2d: AnimatedSprite2D = $Sprite2D
@onready var bullet_scene: PackedScene = preload("res://scenes/game_objects//bullet.tscn")

func _ready():
	is_ready = true
	add_to_group("player")
	%GameManager.double_jump_changed.connect(_on_double_jump_changed)


func _physics_process(delta: float) -> void:
	# Always apply gravity
	velocity += get_gravity() * delta * -up_direction
	if is_on_floor():
		Jump_count = 0

	# Handle jump input
	var max_jumps = 2 if %GameManager.double_jumps else 1
	if Input.is_action_just_pressed("jump") and Jump_count < max_jumps:
		velocity = Vector2(velocity.x, JUMP_VELOCITY * 1.2 * -up_direction.y)
		Jump_count += 1
		
		# Play specific animation for double jump
		if Jump_count == 2:
			sprite_2d.animation = "double_jumping"
			sprite_2d.play()  # Ensure the animation plays
			spawn_particle()
	
	# Animation state
	if not is_on_floor():
		# Only play regular jump animation if not double jumping
		if sprite_2d.animation != "double_jumping":
			sprite_2d.animation = "jumping"
	elif abs(velocity.x) > 1:
		sprite_2d.animation = "running"
	else:
		sprite_2d.animation = "default"

	# GET player input
	var direction := Input.get_axis("left", "right")

	# Update velocity + track last facing dir
	if direction:
		velocity.x = direction * SPEED * 0.7
		
		last_facing_dir = sign(direction)
	else:
		velocity.x = move_toward(velocity.x, 0, 18)

	move_and_slide()

	# Always flip sprite based on last facing direction
	sprite_2d.flip_h = (last_facing_dir == -1)


func _input(event):
	if event.is_action_pressed("fire"):
		_shoot_bullet()

func _shoot_bullet():
	var bullet = bullet_scene.instantiate()
	

	# Set bullet direction based on player facing
	bullet.direction = -1 if sprite_2d.flip_h else 1

	# Optional (optional but useful!):
	print("Bullet direction:", bullet.direction, " | flip_h:", sprite_2d.flip_h)

	get_parent().add_child(bullet)
	bullet.global_position = shoot_point.global_position
	print


func _start_invincibility() -> void:
	if not is_inside_tree():
		return  # 🚨 Prevent calling create_timer on null

	var flash_count = int(invincibility_timer / (flash_duration * 2))
	for i in range(flash_count):
		sprite_2d.self_modulate = flash_color
		await get_tree().create_timer(flash_duration).timeout
		sprite_2d.self_modulate = Color(1, 1, 1)
		await get_tree().create_timer(flash_duration).timeout

	is_invincible = false


func take_damage():
	if not is_ready or is_invincible or not is_inside_tree():
		return

	is_invincible = true
	%GameManager.take_damage()
	velocity.y = JUMP_VELOCITY * 0.6
	velocity.x = JUMP_VELOCITY * 0.5
	await _start_invincibility()

func _on_double_jump_changed(enabled: bool):
	if enabled:
		sprite_2d.self_modulate = Color(1, 1, 0)  # Yellow glow
	else:
		sprite_2d.self_modulate = Color(1, 1, 1)  # Reset to normal

func reverse_gravity(boolean: bool):
	# Flip the sprite vertically when gravity changes
	sprite_2d.flip_v = boolean
	
	if boolean:
		up_direction = Vector2.DOWN
		if has_node("CollisionShape2D"):
			$CollisionShape2D.position = Vector2(0, -5)
	else:
		up_direction = Vector2.UP
		if has_node("CollisionShape2D"):
			$CollisionShape2D.position = Vector2(0, 5)
	
	# Reset velocity to prevent sticking when gravity changes
	velocity.y = 0
		
func spawn_particle():
	var particle_node = particle.instantiate()
	particle_node.position = position
	get_parent().add_child(particle_node)
