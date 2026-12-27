extends Node3D

const Structure = preload("res://ui/title/bay_structure.gd")
@export_range(-15, 15, 0.1) var rotation_degrees_per_second := 6.0
@export_range(0.0, 1.0, 0.01) var camera_drift_metres := 0.38
@onready var manta: Node3D = $Manta
@onready var hover_height := manta.position.y
@onready var camera: Camera3D = $Camera3D
@onready var camera_home := camera.position
var elapsed := 0.0


func _ready() -> void:
	var structure := Structure.new()
	add_child(structure)
	structure.build()
	lighting()
	dress_ship()
	add_mist()
	get_viewport().size_changed.connect(frame_ship)
	frame_ship()


func frame_ship() -> void:
	var size := get_viewport().get_visible_rect().size
	var aspect := size.x / size.y
	var distance := 13.0 * maxf(1, (16.0 / 9) / aspect)
	camera_home.x = -0.085 * aspect * distance
	camera_home.z = distance
	update_camera()


func update_camera() -> void:
	# The three paths repeat together once per minute. Partially track the
	# pad so the gantries shift more than the ship and the menu stays still.
	var phase := elapsed * TAU / 60.0
	var offset := camera_drift_metres * Vector3(
		sin(phase * 3.0), 0.25 * sin(phase * 5.0), 0.4 * sin(phase * 4.0)
	)
	camera.position = camera_home + offset
	camera.rotation.x = -atan((1.13 + offset.y * 0.45) / camera.position.z)
	camera.rotation.y = atan(offset.x * 0.55 / camera.position.z)


func _process(delta: float) -> void:
	elapsed += delta
	update_camera()
	manta.rotation.y += deg_to_rad(rotation_degrees_per_second * delta)
	manta.position.y = hover_height + sin(elapsed * 1.6) * 0.068
	manta.rotation.z = sin(elapsed) * 0.016


func dress_ship() -> void:
	# Override the showroom instance only. Retain the flight model's brighter jets.
	for item: MeshInstance3D in manta.find_children("*", "MeshInstance3D", true, false):
		item.layers = 2
		for index in item.mesh.get_surface_count():
			var base := item.get_active_material(index) as StandardMaterial3D
			if not base or base.resource_name in ["Running lights", "Visor"]:
				continue
			var skin := ShaderMaterial.new()
			skin.shader = preload("res://ui/title/materials/hull.gdshader")
			skin.set_shader_parameter("steel", preload("res://ui/title/materials/metal_plate_02_arm_2k.jpg"))
			skin.set_shader_parameter("paint", base.albedo_color)
			skin.set_shader_parameter("metal", base.metallic)
			skin.set_shader_parameter("finish", base.roughness + 0.08)
			skin.set_shader_parameter("nozzle", base.resource_name in ["Ion", "Core"])
			item.set_surface_override_material(index, skin)
	for side in [-1, 1]:
		var wash := OmniLight3D.new()
		wash.position = Vector3(0.84 * side, -0.44, 2.4)
		wash.light_color = Color("36d9ff")
		wash.omni_range = 2.9
		wash.light_energy = 1.0
		manta.add_child(wash)


func add_mist() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.006
	var cloud := NoiseTexture2D.new()
	cloud.noise = noise
	cloud.seamless = true
	var vapor := ShaderMaterial.new()
	vapor.shader = preload("res://ui/title/materials/mist.gdshader")
	vapor.set_shader_parameter("cloud", cloud)
	for point in [Vector3(-3.2, 0.69, -2), Vector3(3.4, 0.75, -3), Vector3(1, 0.34, -1)]:
		var patch := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(6.7, 1.38)
		quad.material = vapor
		patch.mesh = quad
		patch.layers = 2
		patch.position = point
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(patch)


func lighting() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	world.environment = env
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("24364a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("afccef")
	env.ambient_light_energy = 0.23
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.41
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.012
	env.volumetric_fog_albedo = Color("c6daea")
	env.volumetric_fog_length = 36
	env.volumetric_fog_ambient_inject = 0.15
	add_child(world)
	var probe := ReflectionProbe.new()
	probe.position.y = 3.5
	probe.size = Vector3(20, 13, 30)
	probe.box_projection = true
	probe.interior = true
	probe.cull_mask = 1
	probe.max_distance = 36
	add_child(probe)
	spot(Vector3(4.6, 8.8, -3.2), Vector3(-1.5, 0, 0), Color("ffecd2"), 21, 12, 4)
	spot(Vector3(-3.5, 6.1, 3.5), Vector3.ZERO, Color("c5dcff"), 7, 48, 0.1)
	spot(Vector3(6, 6.7, -3), Vector3(3, 0, -0.4), Color("ff9f51"), 9, 24, 1.4)
	spot(Vector3(-3, 4.5, -12), Vector3(-2, 1, -3), Color("508aca"), 4, 36, 3)
	spot(Vector3(-2, 6, 2), Vector3(-3.4, 5, -4), Color("ffaf61"), 4, 36, 0.2)
	spot(Vector3(4, 7, 0), Vector3(2, 5, -9), Color("ffbf89"), 3, 43, 0.6)
	spot(Vector3(2.6, 6, -5.6), Vector3(-2, 0, -2), Color("dce6ff"), 7, 11, 6)
	spot(Vector3(7, 5, -0.5), Vector3(3.6, 0, 1), Color("ffbc81"), 6, 16, 3)
	# Broad grazing light across the top plating and a second warm rim.
	spot(Vector3(0.2, 6.6, 1.5), Vector3(0, 1, 0), Color("ffddb3"), 7, 41, 0.08)
	spot(Vector3(4.4, 3.7, -2.7), Vector3(0, 1.4, 0), Color("ffa856"), 7, 36, 0.27)
	for i in 4:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(6.7, 3.0, -8 + i * 4)
		lamp.light_color = Color("ff984d")
		lamp.light_energy = 1.6
		lamp.omni_range = 5
		add_child(lamp)


func spot(at: Vector3, target: Vector3, tint: Color, power: float, angle: float, scatter: float) -> void:
	var lamp := SpotLight3D.new()
	add_child(lamp)
	lamp.position = at
	lamp.look_at(target)
	lamp.light_color = tint
	lamp.light_energy = power
	lamp.spot_range = 18
	lamp.spot_angle = angle
	lamp.light_volumetric_fog_energy = scatter
	lamp.shadow_enabled = scatter > 0.3
	lamp.shadow_bias = 0.045
