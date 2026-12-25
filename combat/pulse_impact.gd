extends MeshInstance3D

# Damage and routing stay in the duel. These short-lived visuals have no colliders.
const SHIELD := preload("res://combat/shield_hit.gdshader")
const DURATION := 0.24
const SPARKS := 16
var age := 0.0
var target: Node3D
var shield: ShaderMaterial
var trails := PackedVector3Array()


func ripple(drone: Node3D, point: Vector3) -> void:
	target = drone
	global_position = target.global_position
	var bubble := SphereMesh.new()
	bubble.radius = drone.get_node("HitShape").shape.radius
	bubble.height = bubble.radius * 2
	shield = ShaderMaterial.new()
	shield.shader = SHIELD
	shield.set_shader_parameter("contact", global_position.direction_to(point))
	bubble.material = shield
	mesh = bubble
	cast_shadow = SHADOW_CASTING_SETTING_OFF


func sparks(point: Vector3, normal: Vector3) -> void:
	global_position = point + normal * 0.045
	var surface := ImmediateMesh.new()
	mesh = surface
	cast_shadow = SHADOW_CASTING_SETTING_OFF
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED
	glow.vertex_color_use_as_albedo = true
	glow.emission_enabled = true
	glow.emission = Color(3.3, 0.55, 0.02)
	material_override = glow
	var axis := normal.cross(Vector3.UP if absf(normal.y) < 0.95 else Vector3.RIGHT).normalized()
	for i in SPARKS:
		var radial := axis.rotated(normal, i * 2.4)
		trails.append(radial * (5 + i * 7 % 10) + normal * (2 + i % 4))
	draw_trails(surface)


func draw_trails(surface: ImmediateMesh) -> void:
	surface.clear_surfaces()
	surface.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var time := age + 0.025
	var width := 0.104 * (1.0 - age / DURATION)
	var eye := get_viewport().get_camera_3d()
	var view := global_position.direction_to(eye.global_position) if eye else Vector3.BACK
	for velocity in trails:
		var tip := velocity * time + Vector3.DOWN * 9.8 * time * time
		var across := velocity.cross(view).normalized() * width
		surface.surface_set_color(Color("ff6514"))
		surface.surface_add_vertex(tip - velocity * 0.060)
		surface.surface_set_color(Color("ffdd80"))
		surface.surface_add_vertex(tip + across)
		surface.surface_add_vertex(tip - across)
	surface.surface_end()


func _process(delta: float) -> void:
	age += delta
	if age >= DURATION:
		queue_free()
	elif shield:
		global_position = target.global_position
		shield.set_shader_parameter("age", age / DURATION)
	else:
		draw_trails(mesh as ImmediateMesh)
