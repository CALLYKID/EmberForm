extends Area2D

@export var eject_direction: Vector2 = Vector2(1.0, -0.65) # Direction to blast the player out
@export var eject_speed: float = 980.0
@export var lock_duration: float = 0.22 # Keeps horizontal launch speed from instantly slowing down
@export var cooldown: float = 0.25

@onready var visual: ColorRect = $Visual

var cooldown_timer: float = 0.0
var pulse_time: float = 0.0
var tween: Tween

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	monitoring = true
	visual.pivot_offset = visual.size * 0.5
	ElementVisuals.apply_to(visual, ElementVisuals.Element.SPARK)

func _physics_process(delta: float) -> void:
	pulse_time += delta
	cooldown_timer = maxf(0.0, cooldown_timer - delta)

	
	var shimmer: float = 1.25 + sin(pulse_time * 14.0) * 0.25
	visual.modulate = Color(shimmer * 1.25, shimmer, 0.25, 1.0)

func _on_body_entered(body: Node2D) -> void:
	if cooldown_timer > 0.0 or not body.is_in_group("player"):
		return

	var is_spark: bool = body.has_method("get_current_form") and body.get_current_form() == 3
	if not is_spark:
		return

	cooldown_timer = cooldown
	var dir: Vector2 = eject_direction.normalized()

	if body is CharacterBody2D:
		body.velocity = dir * eject_speed
	
	if "dash_lock_timer" in body:
		body.dash_lock_timer = maxf(body.dash_lock_timer, lock_duration)
	if "air_action_used" in body:
		body.air_action_used = false
	if body.has_method("punch_camera"):
		body.call("punch_camera", 11.0)

	
	visual.modulate = Color(2.8, 2.4, 0.7, 1.0)
	if tween and tween.is_valid():
		tween.kill()
	tween = create_tween()
	tween.tween_property(visual, "scale", Vector2(1.45, 0.65), 0.06)
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(visual, "scale", Vector2.ONE, 0.18)
