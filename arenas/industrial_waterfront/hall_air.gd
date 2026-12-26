@tool
extends Node3D

const GRAIN := preload("res://arenas/industrial_waterfront/grain.tres")
const MIST := preload("res://arenas/industrial_waterfront/mist.gdshader")
const SHAFT := preload("res://arenas/industrial_waterfront/shaft.gdshader")


func _ready() -> void:
	# Two of the louvres below the walkway exhaust into the hall.
	vent(Vector3(-51, 4.3, 230))
	vent(Vector3(-51, 4.3, 186))
	# Keep the pad at Z 144 and the centre firing lane clear.
	work_light(Vector3(-36, 31.7, 192))
	work_light(Vector3(36, 31.7, 160))
	work_light(Vector3(-36, 31.7, 128))


func particles(at: Vector3, motion: ParticleProcessMaterial, steam: bool) -> void:
	var plume := GPUParticles3D.new()
	plume.name = ("Steam" if steam else "Dust") + str(int(at.z))
	plume.position = at
	plume.amount = 32 if steam else 260
	plume.lifetime = 2.4 if steam else 6.0
	plume.preprocess = plume.lifetime
	plume.fixed_fps = 30
	plume.use_fixed_seed = true
	plume.seed = int(at.z)
	plume.visibility_aabb = AABB(Vector3(-3,-3,-5), Vector3(12,12,10)) if steam else AABB(
		Vector3(-6,-14,-6), Vector3(12,28,12))
	plume.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plume.process_material = motion
	var fade := GradientTexture1D.new()
	fade.gradient = Gradient.new()
	fade.gradient.offsets = PackedFloat32Array([0, 0.15, 0.6, 1])
	fade.gradient.colors = PackedColorArray([Color.TRANSPARENT, Color.WHITE, Color(1,1,1,0.6), Color.TRANSPARENT])
	motion.color_ramp = fade
	var sprite := QuadMesh.new()
	sprite.size = Vector2.ONE * (3.4 if steam else 0.055)
	var material := ShaderMaterial.new()
	material.shader = MIST
	material.set_shader_parameter("grain", GRAIN)
	material.set_shader_parameter("steam", steam)
	sprite.material = material
	plume.draw_pass_1 = sprite
	add_child(plume)


func vent(at: Vector3) -> void:
	var motion := ParticleProcessMaterial.new()
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(0.06, 0.27, 1.15)
	motion.direction = Vector3(1, 0.27, 0)
	motion.spread = 14
	motion.initial_velocity_min = 1.8
	motion.initial_velocity_max = 2.6
	motion.gravity = Vector3(-0.45, 1.4, -0.3)
	motion.scale_min = 0.72
	motion.scale_max = 1.25
	particles(at, motion, true)


func work_light(at: Vector3) -> void:
	# A translucent cone bounds the shaft without enabling global volumetric fog.
	var shaft := MeshInstance3D.new()
	shaft.name = "Shaft" + str(int(at.z))
	var cone := CylinderMesh.new()
	cone.top_radius = 1.3
	cone.bottom_radius = 6.5
	cone.height = 30
	cone.cap_top = false
	cone.cap_bottom = false
	var material := ShaderMaterial.new()
	material.shader = SHAFT
	material.set_shader_parameter("grain", GRAIN)
	cone.material = material
	shaft.mesh = cone
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shaft.position = at + Vector3.DOWN * 15
	add_child(shaft)
	var lamp := SpotLight3D.new()
	lamp.position = at
	lamp.rotation.x = -PI / 2
	lamp.light_color = Color("ffc483")
	lamp.light_energy = 24
	lamp.spot_range = 38
	lamp.spot_angle = 12
	add_child(lamp)
	var dust := ParticleProcessMaterial.new()
	dust.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(2.4, 10, 2.4)
	dust.direction = Vector3(0.5, -1, 0.2)
	dust.spread = 48
	dust.initial_velocity_min = 0.15
	dust.initial_velocity_max = 0.52
	dust.gravity = Vector3.ZERO
	dust.scale_min = 0.4
	dust.scale_max = 1.2
	particles(shaft.position + Vector3.DOWN, dust, false)
