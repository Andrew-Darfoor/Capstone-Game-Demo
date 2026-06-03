extends CharacterBody2D

@export var SPEED: float = 40.0 

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player_detection_area: Area2D = $PlayerDetectionArea

var is_awake := false
var player: Node = null


var bounced_recently := false
var bounce_timer := 0.2  # seconds to fly in bounced direction before resuming tracking

func _ready():
	player_detection_area.body_entered.connect(_on_player_detected)
	$Area2D.area_entered.connect(_on_area_entered) # For bullets
	$Area2D.body_entered.connect(_on_area_2d_body_entered) # For player damage

	sprite.play("idle")

func _physics_process(delta):
	_move_and_track(delta)
	

		#sprite.play("flight")
func _move_and_track(delta):
	if is_awake and player:
		if bounced_recently:
			move_and_slide()

			# Flip sprite
			if velocity.x != 0:
				sprite.flip_h = velocity.x > 0

			# Countdown timer
			bounce_timer -= delta
			if bounce_timer <= 0:
				bounced_recently = false
		else:
			# Track player
			
			var to_player: Vector2 = (player.global_position - global_position).normalized()
			velocity = to_player * SPEED
			move_and_slide()

			# Flip sprite
			if velocity.x != 0:
				sprite.flip_h = velocity.x > 0

		# Check collisions
		if is_on_wall():
			velocity.x = -velocity.x
			_trigger_bounce()
		if is_on_floor() or is_on_ceiling():
			velocity.y = -velocity.y
			_trigger_bounce()
	
func _trigger_bounce():
	bounced_recently = true
	bounce_timer = 0.2  # reset timer

func _on_player_detected(body):
	if body.name == "CharacterBody2D" and not is_awake:
		
		player = body
		var animation: StringName = sprite.get_animation()
		print_debug("Animation: " + animation)
		sprite.set_animation("awake")
		animation = sprite.get_animation()
		print_debug("Animation After: " + animation)
		sprite.play("awake")
		await sprite.animation_finished
		is_awake = true
		sprite.set_animation("flight")
		sprite.play("flight")

func _on_area_entered(area):
	if area.is_in_group("bullets"):
		disconnect_signals()
		queue_free()

func _on_area_2d_body_entered(body):
	if body.name == "CharacterBody2D":
		if body.has_method("take_damage"):
			body.take_damage()

func disconnect_signals():
	if player_detection_area.body_entered.is_connected(_on_player_detected):
		player_detection_area.body_entered.disconnect(_on_player_detected)
	if $Area2D.area_entered.is_connected(_on_area_entered):
		$Area2D.area_entered.disconnect(_on_area_entered)
	if $Area2D.body_entered.is_connected(_on_area_2d_body_entered):
		$Area2D.body_entered.disconnect(_on_area_2d_body_entered)
