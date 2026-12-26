extends Node3D

@export var raining := false
@onready var pilot: CharacterBody3D = $"../Craft"
# Arenas with drying surfaces can supply the local wetness at the craft.
var surface_water: Callable
var exposed := false
var open_sky_time := 0.0
var spray := GPUParticles3D.new()
var shower := GPUParticles3D.new()


func _ready() -> void:
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(24, 0.3, 24)
	motion.direction = Vector3(0.08,-1,0)
	motion.spread = 3
	motion.initial_velocity_min = 22
	motion.initial_velocity_max = 28
	motion.gravity = Vector3.DOWN * 9.8
	var streak := BoxMesh.new()
	streak.size = Vector3(0.009,0.27,0.009)
	var water := StandardMaterial3D.new()
	water.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.albedo_color = Color(0.69,0.84,1,0.38)
	streak.material = water
	shower.process_material = motion
	shower.draw_pass_1 = streak
	shower.amount = 4200
	shower.lifetime = 0.82
	shower.preprocess = 0.8
	shower.fixed_fps = 60
	shower.visibility_aabb = AABB(Vector3(-54,-30,-54),Vector3(108,36,108))
	shower.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shower.emitting = false
	shower.visible = false
	add_child(shower)
	build_spray()


func build_spray() -> void:
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(2.2, 0.06, 0.36)
	motion.direction = Vector3.UP
	motion.spread = 58
	motion.initial_velocity_min = 3
	motion.initial_velocity_max = 9
	motion.gravity = Vector3.DOWN * 16
	var fade := GradientTexture1D.new()
	fade.gradient = Gradient.new()
	fade.gradient.colors = [Color("addef637"), Color("97dfff00")]
	motion.scale_min = 0.35
	motion.scale_max = 1.4
	motion.color_ramp = fade
	var droplet := QuadMesh.new()
	droplet.size = Vector2(0.13, 0.53)
	var water := StandardMaterial3D.new()
	var mist := GradientTexture2D.new()
	mist.fill = GradientTexture2D.FILL_RADIAL
	mist.fill_from = Vector2(0.5, 0.5)
	mist.fill_to = Vector2(1, 0.5)
	mist.gradient = Gradient.new()
	mist.gradient.colors = [Color.WHITE, Color(1, 1, 1, 0)]
	water.albedo_texture = mist
	water.albedo_color = Color(0.55, 0.83, 1.0, 0.26)
	water.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	water.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.vertex_color_use_as_albedo = true
	droplet.material = water
	spray.draw_pass_1 = droplet
	spray.process_material = motion
	spray.amount = 420
	spray.lifetime = 0.21
	spray.fixed_fps = 60
	spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spray.visibility_aabb = AABB(Vector3(-18, -5, -18), Vector3(36, 12, 36))
	add_child(spray)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_rain"):
		raining = not raining


func update_spray() -> void:
	var speed := Vector2(pilot.velocity.x, pilot.velocity.z).length()
	var drive := smoothstep(13, 53, speed)
	spray.global_transform = pilot.global_transform.translated_local(Vector3(0, -2.2, 0.6))
	if not surface_water.is_valid():
		# Keep the original boulevard response in arenas with permanently wet roads.
		spray.amount_ratio = drive if pilot.is_on_floor() and pilot.position.y < 4.5 else 0.0
		return

	spray.amount_ratio = 0.0
	var wet: float = surface_water.call(spray.global_position)
	if drive * wet <= 0.0:
		return
	# Probe below the exhaust, including during takeoff and landing on a slope.
	var origin := spray.global_position + Vector3.UP * 2.2
	var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * 5.0, 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return
	var ground: Vector3 = hit.position
	spray.global_position = ground + Vector3.UP * 0.2
	spray.amount_ratio = drive * wet * (1.0 - smoothstep(2.6, 5.0, origin.y - ground.y))


func _physics_process(delta: float) -> void:
	update_spray()
	var outside := false
	if raining:
		var eye := pilot.global_position + Vector3.UP * 0.65
		var roof := PhysicsRayQueryParameters3D.create(eye,eye + Vector3.UP * 40,1)
		outside = get_world_3d().direct_space_state.intersect_ray(roof).is_empty()
		# Lead the moving craft by the time the rain takes to reach eye level.
		var lead := Vector3(pilot.velocity.x,0,pilot.velocity.z) * 0.36
		shower.global_position = eye + Vector3.UP * 10 + lead
	# Passing a narrow skylight at speed should not restart the entire shower.
	open_sky_time = minf(open_sky_time + delta, 0.08) if outside else 0.0
	outside = open_sky_time >= 0.08
	if outside != exposed:
		exposed = outside
		shower.visible = exposed
		shower.emitting = exposed
		if exposed:
			shower.restart()
