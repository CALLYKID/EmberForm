extends Area2D

@export var flow_direction: Vector2 = Vector2(1.0, -0.25)
@export var boost_speed: float = 520.0
@export var flow_speed: float = 1.6

@onready var visual: ColorRect = $Visual
@onready var shape: CollisionShape2D = $CollisionShape2D

var flow_time: float = 0.0
var flow_shader_mat: ShaderMaterial

const WATER_FLOW_SHADER := """
shader_type canvas_item;

uniform vec2 flow_dir = vec2(0.0, 1.0);
uniform float flow_speed = 1.6;
uniform vec4 base_color : source_color = vec4(0.15, 0.78, 1.0, 0.85);
uniform vec4 streak_color : source_color = vec4(0.75, 0.96, 1.0, 0.95);

void fragment() {
	vec2 dir = length(flow_dir) > 0.001 ? normalize(flow_dir) : vec2(0.0, 1.0)
	vec2 scrolled_uv = UV - dir * TIME * flow_speed;
	
	float band_a = sin(scrolled_uv.y * 28.0 + sin(scrolled_uv.x * 12.0) * 1.5) * 0.5 +0.5;
	float band_b = sin(scrolled_uv.y * 52.0 - TIME * flow_speed * 6.0) * 0.5 + 0.5;
	float streak = smoothstep(0.68, 0.96, band_a * 0.7 + band_b * 0.3);
	
	vec4 col = mix(base_color, streak_color, streak * 0.65);
	COLOR = col;
}
"""

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	ElementVisuals.apply_to(visual, ElementVisuals.Element.WATER)
	monitoring = true
	

func _physics_process(delta: float) -> void:
	flow_time += delta
	if flow_shader_mat:
		flow_shader_mat.set_shader_parameter("flow_dir", flow_direction)
		flow_shader_mat.set_shader_parameter("flow_speed", flow_speed)
	
	for body in get_overlapping_bodies():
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
		visual.pivot_offset = visual.size * 0.5
		pulse.tween_property(visual, "scale", Vector2(1.08, 0.88), 0.1)
		pulse.tween_property(visual, "scale", Vector2.ONE, 0.16)

func _on_body_exited(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	shape.set_deferred("disabled", false)
