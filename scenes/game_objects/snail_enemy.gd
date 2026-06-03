extends CharacterBody2D

@onready var game_manager: Node = %GameManager

# Movement constants
const SPEED := 40.0
const GRAVITY := 1000.0
const HITSTUN_GRAVITY := 500.0

# Enemy state
var direction := -1  # Start moving left
var health := 2
var is_in_hitstun := false
var hitstun_timer := 0.0
const HITSTUN_DURATION := 0.3  # Slightly shorter for better gameplay

# Visual components
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var wall_check: RayCast2D = $WallCheck
@onready var ground_check: RayCast2D = $GroundCheck

# Hit reaction config
@export var flash_color: Color = Color(1, 0, 0)
@export var flash_duration := 0.1
const BOUNCE_Y := -200  # Balanced vertical bounce
const BOUNCE_X := 150   # Reasonable knockback

func _ready():
	add_to_group("snails")
	wall_check.enabled = true
	ground_check.enabled = true
	$Area2D.area_entered.connect(_on_area_entered)

func _physics_process(delta):
	# Handle hitstun state
	if is_in_hitstun:
		hitstun_timer -= delta
		if hitstun_timer <= 0:
			is_in_hitstun = false
		
		# Apply reduced gravity during hitstun
		velocity.y += HITSTUN_GRAVITY * delta
	else:
		# Normal movement
		velocity.x = direction * SPEED
		velocity.y += GRAVITY * delta
	
	# Movement and collision
	var was_flipped = false
	move_and_slide()
	
	# Wall and ledge detection (only when not in hitstun)
	if not is_in_hitstun:
		if wall_check.is_colliding() or not ground_check.is_colliding():
			_flip_direction()
			was_flipped = true
	
	# Handle slide collisions
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		if collider.is_in_group("snails") or collider.name == "TileMap":
			if sign(collision.get_normal().x) == -direction and not was_flipped:
				_flip_direction()
	
	# Visual updates
	sprite.flip_h = direction > 0
	sprite.play("movement")

func _flip_direction():
	direction *= -1
	wall_check.target_position.x *= -1
	ground_check.target_position.x *= -1

func _on_area_entered(area):
	if area.is_in_group("bullets"):
		# Calculate hit direction (1 = from right, -1 = from left)
		var hit_direction = sign(area.global_position.x - global_position.x)
		_take_damage(hit_direction)
		area.queue_free()

func _on_area_2d_body_entered(body):
	if body.name == "CharacterBody2D":
		var y_delta = position.y - body.position.y
		if y_delta > 450:
			print("on top of snail")
		elif body.has_method("take_damage"):
			body.take_damage()

func _take_damage(hit_direction):
	health -= 1
	_bounce_on_hit(hit_direction)
	await _flash_red()
	
	if health <= 0:
		queue_free()

func _bounce_on_hit(hit_direction):
	is_in_hitstun = true
	hitstun_timer = HITSTUN_DURATION

	# Apply bounce forces (now using hit_direction)
	velocity.y = BOUNCE_Y
	velocity.x = BOUNCE_X * -hit_direction  
	
	# Only flip movement direction if it makes sense for your game design
	# Remove these lines if you don't want automatic direction flipping
	if sign(hit_direction) != direction:
		direction *= -1
		wall_check.target_position.x *= -1
		ground_check.target_position.x *= -1


func _flash_red():
	sprite.self_modulate = flash_color
	await get_tree().create_timer(flash_duration).timeout
	sprite.self_modulate = Color(1, 1, 1)
	
