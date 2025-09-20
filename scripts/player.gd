extends CharacterBody3D

@export var walk_speed : float = 5.0
@export var run_speed : float = 10.0
@export var jump_strength : float = 10.0
@export var gravity : float = 30.0
@export var crouch_speed : float = 2.5
@export var turn_speed : float = 8.0

@onready var animation_player : AnimationPlayer = $Barbarian/AnimationPlayer
@onready var idle_anim : String = "Idle"
@onready var walk_anim : String = "Walking_B"
@onready var run_anim : String = "Running_A"
@onready var jump_anim : String = "Jump_Full_Short"

var is_jumping : bool = false
var input_vector : Vector3 = Vector3.ZERO

func _process(delta):
	handle_input(delta)
	update_animation()
	rotate_towards_movement(delta)

func handle_input(delta):
	input_vector = Vector3.ZERO
	if Input.is_action_pressed("forward"):
		input_vector.z -= 1
	if Input.is_action_pressed("backward"):
		input_vector.z += 1
	if Input.is_action_pressed("left"):
		input_vector.x -= 1
	if Input.is_action_pressed("right"):
		input_vector.x += 1
	input_vector = input_vector.normalized()
	var speed = walk_speed
	if Input.is_action_pressed("run"):
		speed = run_speed
	velocity.x = input_vector.x * speed
	velocity.z = input_vector.z * speed
	if is_on_floor():
		is_jumping = false
		if Input.is_action_pressed("jump") and not is_jumping:
			velocity.y = jump_strength
			is_jumping = true
	else:
		velocity.y -= gravity * delta
	
	move_and_slide()

func update_animation():
	if is_on_floor():
		if input_vector.length() > 0:
			if Input.is_action_pressed("run"):
				animation_player.play(run_anim)
			else:
				animation_player.play(walk_anim)
		else:
			animation_player.play(idle_anim)
	else:
		if velocity.y > 0:
			animation_player.play(jump_anim)
		elif velocity.y < 0:
			animation_player.play(jump_anim)

func rotate_towards_movement(delta):
	if input_vector.length() > 0:
		var direction = Vector3(input_vector.x, 0, input_vector.z).normalized()
		look_at(global_position - direction, Vector3.UP)
