extends CharacterBody2D
enum Form{FIRE, WATER, ICE, SPARK}

@export var gravity: float = 1480.0
@export var jump_velocity: float = -700.0

@export var form_textures: Dictionary = {
	Form.FIRE: preload("res://ASSETS/FORMS/fire.svg"),
	Form.WATER: preload("res://ASSETS/FORMS/water.svg"),
	Form.ICE: preload("res://ASSETS/FORMS/ice.svg"),
	Form.SPARK: preload("res://ASSETS/FORMS/spark.svg"),
}
@export var form_tints: Dictionary = {
	Form.FIRE: Color(1.6, 0.55, 0.25, 1.0),
	Form.WATER: Color(0.3, 1.1, 1.8, 1.0),
	Form.ICE: Color(0.75, 1.65, 2.0, 1.0),
	Form.SPARK: Color(1.9, 1.65, 0.35, 1.0),
}
@export var form_stats: Dictionary = {
	Form.FIRE: {"speed": 380.0, "accel": 2500.0, "friction": 2200.0, "dash": 760.0},
	Form.WATER: {"speed": 340.0, "accel": 2200.0, "friction": 1400.0, "dash": 680.0},
	Form.ICE: {"speed": 440.0, "accel": 1500.0, "friction": 420.0, "dash": 0.0},
	Form.SPARK: {"speed": 360.0, "accel": 3600.0, "friction": 3000.0, "dash":1150.0},
	}

var current_form:Form = Form.FIRE
var facing: float = 1.0
var coyote_timer: float = 0.0
var jump_buffer: float = 0.0
var air_action_used: bool = false
var shift_tween: Tween
var trail_points: Array[Vector2] = []
var dash_loc
@onready var form_sprite: Sprite2D = $FormSprite
@onready var shift_burst: GPUParticles2D = $ShiftBurst
@onready var trail: Line2D = $Trail
@onready var camera: Camera2D = $GameCamera

func _ready() -> void:
	apply_form(current_form, false)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("form_fire"):
		apply_form(Form.FIRE)
	if event.is_action_pressed("form_water"):
		apply_form(Form.WATER)
	if event.is_action_pressed("form_ice"):
		apply_form(Form.ICE)
	if event.is_action_pressed("form_spark"):
		apply_form(Form.SPARK)
	if event.is_action_pressed("jump"):
		jump_buffer = 0.12
	if event.is_action_pressed("form_action"):
		trigger_form_action()

func _physics_process(delta: float) -> void:
	if is_on_floor():
		coyote_timer = 0.1
		air_action_used = false
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)
		velocity.y = minf(velocity.y + gravity * delta, 980.0)
	jump_buffer = maxf(0.0, jump_buffer - delta)
	
	var dir := Input.get_axis("move_left", "move_right")
	if dir != 0.0:
		facing = signf(dir)
	
	
	var stats: Dictionary = form_stats[current_form]
	var rate : float = stats["accel"] if dir != 0.0 else stats["friction"]
	velocity.x = move_toward(velocity.x, dir * stats["speed"], rate * delta)
	
	if jump_buffer > 0.0 and coyote_timer > 0.0:
		velocity.y = jump_velocity
		jump_buffer = 0.0
		coyote_timer = 0.0
		pulse_sprite(Vector2(0.75, 1.32))
	
	if Input.is_action_just_released("jump") and velocity.y < -180.0:
		velocity.y *= 0.55
		
	move_and_slide()
	
	form_sprite.rotation = lerpf(form_sprite.rotation, velocity.x * 0.00045, 14.0 * delta)
	form_sprite.flip_h = facing < 0.0
	update_trail()
	camera.offset = camera.offset.lerp(Vector2.ZERO, 16.0 * delta)

func trigger_form_action() -> void:
	if air_action_used and not is_on_floor():
		return
	air_action_used = true
	shift_burst.restart()
	
	match current_form:
		Form.FIRE:
			velocity.y = -640.0
			punch_camera(8.0)
			pulse_sprite(Vector2(0.7, 1.45))
		Form.WATER:
			velocity.y = 860.0
			velocity.x *= 0.3
			punch_camera(9.0)
			pulse_sprite(Vector2(0.65, 1.5))
		Form.ICE:
			velocity.x = 0.0
			punch_camera(7.0)
			pulse_sprite(Vector2(1.4, 0.7))
		Form.SPARK:
			velocity.x = facing * 880.0
			velocity.y = -60.0
			punch_camera(10.0)
			pulse_sprite(Vector2(1.55, 0.6))




func apply_form(new_form: Form, animate: bool = true) -> void:
	if new_form == current_form and animate:
		return
	current_form = new_form
	var tint: Color = form_tints[current_form]
	form_sprite.texture = form_textures[current_form]
	form_sprite.modulate = tint
	trail.default_color = Color(tint.r, tint.g, tint.b, 0.65)
	if shift_burst.process_material is ParticleProcessMaterial:
		shift_burst.process_material.color = tint
	if not animate:
		return
	shift_burst.restart()
	punch_camera(5.0)
	pulse_sprite(Vector2(1.38, 0.72))
	

func pulse_sprite(start_scale: Vector2) -> void:
	if shift_tween and shift_tween.is_valid():
		shift_tween.kill()
	form_sprite.scale = start_scale
	shift_tween = create_tween()
	shift_tween.set_trans(Tween.TRANS_BACK)
	shift_tween.set_ease(Tween.EASE_OUT)
	shift_tween.tween_property(form_sprite, "scale", Vector2.ONE, 0.22)
	
func punch_camera(intensity: float) -> void:
	camera.offset = Vector2(randf_range(-intensity, intensity), randf_range(-intensity, intensity))

func update_trail() -> void:
	trail_points.push_front(global_position)
	if trail_points.size() > 14:
		trail_points.pop_back()
	trail.points = PackedVector2Array(trail_points)


















































































#REVIEWER IM TESTING!
