extends Node

@onready var points_label: Label = %"points label"
@export var hearts : Array[Node]

var points = 0
var lives = 3
var double_jumps = false
var double_jump_timer: Timer = null
var points_since_last_heart = 0  # Track points between heart rewards
signal double_jump_changed(enabled: bool)


func take_damage():
	lives -= 1
	_update_hearts_display()
	if lives == 0:
		get_tree().reload_current_scene()

func add_points():
	points += 1
	points_since_last_heart += 1
	points_label.text = "Points: " + str(points)
	
	# Check for heart reward every 5 points
	if points_since_last_heart >= 5 and lives < hearts.size():
		var hearts_to_add = floor(points_since_last_heart / 5)
		lives = min(lives + hearts_to_add, hearts.size())
		points_since_last_heart %= 5  # Keep remainder
		_update_hearts_display()
		print("Gained ", hearts_to_add, " heart(s)! Total lives: ", lives)

func _update_hearts_display():
	for i in range(hearts.size()):
		hearts[i].visible = (i < lives)

func dub_jump():
	double_jumps = true
	print("Double jump enabled")
	emit_signal("double_jump_changed", true)

	if double_jump_timer != null:
		double_jump_timer.stop()
		double_jump_timer.queue_free()

	double_jump_timer = Timer.new()
	double_jump_timer.wait_time = 7
	double_jump_timer.one_shot = true
	double_jump_timer.autostart = true
	add_child(double_jump_timer)
	double_jump_timer.timeout.connect(_disable_double_jump)

func _disable_double_jump():
	double_jumps = false
	emit_signal("double_jump_changed", false)
	print("Double jump disabled")

	if double_jump_timer != null:
		double_jump_timer.queue_free()
		double_jump_timer = null



	




	
