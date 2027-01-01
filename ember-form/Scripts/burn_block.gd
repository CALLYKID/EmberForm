extends StaticBody2D

@export var respawn_delay: float = 4.0

var is_burned: bool = false
var respawn_timer: float = 0.0
var idle_time: float = 0.0

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var visual: ColorRect = $Visual
@onready var burn_zone: Area2D = $BurnZone


func _ready() -> void:
	burn_zone.body_entered.connect(_on_body_entered)
	visual.position = Vector2(-24.0, -60.0)
	visual.size = Vector2(48.0, 120.0)
	ElementVisuals.apply_to(visual, ElementVisuals.Element.FIRE)
	set_burned(false)
func _physics_process(delta: float) -> void:
	if is_burned:
		respawn_timer -= delta
		if respawn_timer <= 0.0:
			set_burned(false)
		return
	idle_time += delta
	var pulse := 1.0 + sin(idle_time * 7.0) * 0.08
	visual.modulate = Color(pulse, 0.85 + cos(idle_time * 9.0) * 0.15, 0.75, 1.0)
	
	
func _on_body_entered(body: Node2D) -> void:
	if is_burned or not body.is_in_group("player"):
		return
	if body.has_method("get_current_form") and body.get_current_form() == 0:
		
		if body.has_method("punch_camera"):
			body.punch_camera(7.0)
		var flash := create_tween()
		visual.modulate = Color(2.4, 1.4, 0.6, 1.0)
		flash.tween_interval(0.06)
		flash.tween_callback(set_burned.bind(true))
		
	else:
		var nudge := create_tween()
		nudge.tween_property(visual, "scale", Vector2(0.92, 1.05), 0.07)
		nudge.tween_property(visual, "scale", Vector2.ONE, 0.09)

func set_burned(burned: bool) -> void:
	var tween := create_tween().set_parallel(true)
	is_burned = burned
	respawn_timer = respawn_delay
	collision.set_deferred("disabled", burned)
	if burned:
		tween.tween_property(visual, "scale", Vector2(1.25, 0.08), 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		visual.color = Color(1.6, 0.5, 0.15, 1.0)
		tween.tween_property(visual, "modulate:a", 0.0, 0.22)
	else:
		visual.scale = Vector2(0.25, 0.25)
		visual.modulate.a = 0.0
		tween.tween_property(visual, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(visual, "modulate:a", 0.92, 0.2)
		visual.color = Color(1.4, 0.42, 0.15, 0.92)
