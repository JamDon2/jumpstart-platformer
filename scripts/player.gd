extends CharacterBody2D


@export var SPEED = 200.0
@export var JUMP_VELOCITY = -500.0
@export var AIR_JUMP_VELOCITY = -350.0

@export var SHAKE_MIN_LANDING_VELOCITY: float = 350.0
@export var SHAKE_MAX_LANDING_VELOCITY: float = 1000.0

@onready var jump_sound = $JumpSound
@onready var air_jump_sound = $AirJumpSound
@onready var land_sound = $LandSound

var has_air_jumped = false
var is_dead = false

func _physics_process(delta: float) -> void:
	if global_position.y > 1000 and not is_dead:
		handle_death()
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("jump") and is_on_floor():
		jump_sound.play()
		velocity.y = JUMP_VELOCITY
	elif Input.is_action_just_pressed("jump") and not has_air_jumped:
		has_air_jumped = true
		air_jump_sound.play()
		velocity.y = AIR_JUMP_VELOCITY

	var direction := Input.get_axis("left", "right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED / 20)
	
	var was_on_floor = is_on_floor()
	var impact_velocity = velocity.y
	move_and_slide()
	var just_landed = is_on_floor() and not was_on_floor
	
	if is_on_floor():
		has_air_jumped = false
	
	if just_landed and impact_velocity > SHAKE_MIN_LANDING_VELOCITY:
		land_sound.play()
		var fall_intensity = remap(impact_velocity, SHAKE_MIN_LANDING_VELOCITY, SHAKE_MAX_LANDING_VELOCITY, 0.0, 1.0)
		fall_intensity = clamp(fall_intensity, 0.0, 1.0)

		SignalBus.camera_shake_requested.emit(lerp(2.0, 10.0, fall_intensity), lerp(0.1, 0.3, fall_intensity))

func handle_death():
	is_dead = true
	SignalBus.player_died.emit()
