class_name ElementVisuals
extends RefCounted

enum Element {FIRE, WATER, ICE, SPARK}

static func apply_to(visual: ColorRect, element: Element, icon_alpha: float = 0.22) -> void:
	if visual == null:
		return
	var center := visual.size * 0.5
	var min_dim := minf(visual.size.x, visual.size.y)
	var icon_radius := clampf(min_dim * 0.26, 10.0, 26.0)
	
	_add_center_symbol(visual, element, center, icon_radius, icon_alpha)
	_add_element_particles(visual, element, center)
	
static func _add_center_symbol(parent: Control, element: Element, center: Vector2, r: float, alpha: float) -> void:
	match element:
		Element.FIRE:
			var flame := Polygon2D.new()
			flame.position = center
			flame.color = Color(1.0, 0.92, 0.75, alpha)
			flame.polygon = PackedVector2Array([
				Vector2(0.0, -r),
				Vector2(r * 0.55, -r * 0.55),
				Vector2(r * 0.65, r * 0.45),
				Vector2(0.0, r * 0.95), 
				Vector2(-r * 0.65, r * 0.45),
				Vector2(-r * 0.55, -r * 0.15),
			])
			parent.add_child(flame)
		Element.WATER:
			var drop := Polygon2D.new()
			drop.position = center
			drop.color = Color(1.0, 0.92, 0.75, alpha)
			drop.polygon = PackedVector2Array([
				Vector2(0.0, -r),
				Vector2(r * 0.58, 0.0),
				Vector2(r * 0.62, r * 0.52),
				Vector2(0.0, r * 0.9), 
				Vector2(-r * 0.62, r * 0.52),
				Vector2(-r * 0.58, -r * 0.0),
			])
			parent.add_child(drop)
		Element.ICE:
			var holder := Polygon2D.new()
			holder.position = center
			parent.add_child(holder)
			for i in 3:
				var spoke := Line2D.new()
				spoke.width = maxf(2.0, r * 0.14)
				spoke.default_color = Color(0.92, 1.0, 1.0, alpha)
				var angle := deg_to_rad(i * 60.0)
				var dir := Vector2.from_angle(angle) * r
				spoke.points = PackedVector2Array([-dir, dir])
				holder.add_child(spoke)
		Element.SPARK:
			var bolt := Polygon2D.new()
			bolt.position = center
			bolt.color = Color(1.0, 0.92, 0.75, alpha)
			bolt.polygon = PackedVector2Array([
				Vector2(r * 0.15, -r),
				Vector2(-r * 0.45, -r * 0.08),
				Vector2(0.0, r * 0.08),
				Vector2(-r * 0.15, r), 
				Vector2(r * 0.45, -r * 0.08),
				Vector2(0.0, -r * 0.08),
			])
			parent.add_child(bolt)

static func _add_element_particles(parent: Control, element: Element, center: Vector2) -> void:
	var p := CPUParticles2D.new()
	p.position = center
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = parent.size * 0.46
	p.amount = 10
	p.preprocess = 1.0
	
	match element:
		Element.FIRE:
			p.direction = Vector2(0.0, -1.0)
			p.spread = 22.0
			p.gravity = Vector2(0.0, -18.0)
			p.initial_velocity_min = 18.0
			p.initial_velocity_max = 38.0
			p.lifetime = 1.1
			p.scale_amount_min = 18.0
			p.scale_amount_max = 3.5
			p.color = Color(1.4, 0.65, 0.2, 0.85)
		Element.WATER:
			p.direction = Vector2(0.0, -1.0)
			p.spread = 15.0
			p.gravity = Vector2(0.0, -12.0)
			p.initial_velocity_min = 12.0
			p.initial_velocity_max = 26.0
			p.lifetime = 1.3
			p.scale_amount_min = 2.0
			p.scale_amount_max = 4.0
			p.color = Color(0.8, 0.96, 1.0, 0.65)
		Element.ICE:
			p.direction = Vector2(0.0, 1.0)
			p.spread = 35.0
			p.gravity = Vector2(0.0, 8.0)
			p.initial_velocity_min = 8.0
			p.initial_velocity_max = 18.0
			p.lifetime = 1.6
			p.scale_amount_min = 2.0
			p.scale_amount_max = 3.5
			p.color = Color(0.9, 1.0, 1.0, 0.75)
		Element.SPARK:
			p.direction = Vector2(0.0, -1.0)
			p.spread = 180.0
			p.gravity = Vector2.ZERO
			p.initial_velocity_min = 35.0
			p.initial_velocity_max = 75.0
			p.lifetime = 0.35
			p.scale_amount_min = 1.5
			p.scale_amount_max = 3.0
			p.color = Color(1.6, 1.45, 0.35, 0.95)
	parent.add_child(p)
	
