extends Area2D

@export var flow_direction: Vector2 = Vector2(1.0, -0.25)
@export var boost_speed: float = 520.0
@export var pass_through_in_water_form: bool = true

@onready var visual: ColorRect = $Visual
@onready var shape: CollisionShape2D = $CollisionShape2D

var flow_time: float = 0.0

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	monitoring = true
	

func _physics_process(delta: float) -> void:
	flow_time += delta
	var wave := 1.0 + sin(flow_time * 8.0) * 0.06
	visual.scale.y = wave
	visual.modulate = Color(0.85 + sin(flow_time * 6.0) * 0.15, 0.95, 1.15, 0.85)
	
	for body in get_overlapping_bodies():
		print("overlap:", body.name, " in_player:", body.is_in_group("player"), " form:", body.get_current_form() if body.has_method("get_current_form") else "no_method")
		if not body.is_in_group("player"):
			continue
		if body.has_method("get_current_form") and body.get_current_form() == 1:
			var dir := flow_direction.normalized()
			body.velocity = body.velocity.lerp(dir * boost_speed, 0.25)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if body.has_method("get_current_form") and body.get_current_form() == 1:
		if body.has_method("punch_camera"):
			body.punch_camera(5.0)
		var pulse := create_tween()
		pulse.tween_property(visual, "scale", Vector2(1.08, 0.85), 0.1)
		pulse.tween_property(visual, "scale", Vector2.ONE, 0.16)

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	shape.set_deferred("disabled", false)
