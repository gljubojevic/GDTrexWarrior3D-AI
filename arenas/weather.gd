extends Node3D

@export var raining := false
@onready var pilot: CharacterBody3D = $"../Craft"
var exposed := false
var open_sky_time := 0.0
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


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_rain"):
		raining = not raining


func _physics_process(delta: float) -> void:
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
