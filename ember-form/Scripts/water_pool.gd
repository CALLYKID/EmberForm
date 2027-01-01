extends StaticBody2D

@export var thaw_delay: float = 3.5


var time: float = 0.0
var is_frozen:bool = false
var thaw_timer:float = 0.0

@onready var visual: ColorRect = $Visual
@onready var freeze_zone: Area2D = $FreezeZone
@onready var collision: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	set_frozen(false)
	ElementVisuals.apply_to(visual, ElementVisuals.Element.ICE)
	freeze_zone.body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	if not is_frozen:
		time+= delta
		visual.position.y = -12.0 + sin(time * 3.5) * 2.5
		visual.scale.y = 1.0 + cos(time * 4.5) * 0.06
	else:
		visual.position.y = -12.0
		visual.scale.y = 1.0
	thaw_timer -= delta
	if thaw_timer <= 0.0:
		set_frozen(false)

func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if body.has_method("get_current_form") and body.get_current_form() == 2:
		set_frozen(true)
func set_frozen(frozen: bool) -> void:
	is_frozen = frozen
	thaw_timer = thaw_delay
	collision.set_deferred("disabled", not frozen)
	if frozen:
		visual.color = Color(0.75, 1.85, 2.2, 0.9)
	else:
		visual.color = Color(0.2, 0.75, 1.4, 0.55)
	
