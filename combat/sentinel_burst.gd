extends Node3D

# Presentation only. All motion is relative to the spawn pose, with no collision bodies.
const DURATION := 0.85
const SPARK_COUNT := 144
var age := 0.0
var sparks := ImmediateMesh.new()
var velocities := PackedVector3Array()
@onready var plume: MeshInstance3D = $Plume
@onready var core: MeshInstance3D = $Core
@onready var light: OmniLight3D = $Flash


func _ready() -> void:
	$Sparks.mesh = sparks
	for i in SPARK_COUNT:
		var angle := i * 2.4 + 0.13 * sin(i * 5.3)
		var axis := Vector3(cos(angle), sin(angle), sin(i * 3.7) * 0.55)
		velocities.append(axis * (6 + i * 13 % 25))
	for part: MeshInstance3D in $Armor.get_children():
		var radial := part.position.normalized()
		var speed := 6.5 + 2.5 * sin(part.get_index() * 7.3)
		var velocity := radial * speed + Vector3.UP * 3.0
		var axis := Vector3(radial.y, -radial.x, sin(speed)).normalized()
		var tumble := create_tween().set_parallel()
		tumble.tween_method(fly_piece.bind(part, part.position, velocity, axis), 0.0, DURATION, DURATION)
		tumble.tween_property(part, "scale", Vector3.ONE * 0.01, 0.35).set_delay(DURATION - 0.35)


func fly_piece(time: float, part: MeshInstance3D, origin: Vector3, velocity: Vector3, axis: Vector3) -> void:
	part.position = origin + velocity * time + Vector3.DOWN * 4.9 * time * time
	part.position.y = maxf(part.position.y, -global_position.y + 0.12)
	part.quaternion = Quaternion(axis, time * 8.0)


func _process(delta: float) -> void:
	age += delta
	if age >= DURATION:
		queue_free()
		return
	core.set_instance_shader_parameter("age", age)
	plume.set_instance_shader_parameter("progress", age / DURATION)
	light.light_energy = 12.0 * exp(-age * 10.0)
	draw_sparks()


func draw_sparks() -> void:
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	var view := to_local(camera.global_position).normalized()
	sparks.clear_surfaces()
	sparks.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in SPARK_COUNT:
		var life := 1.0 - age / (0.32 + (i % 13) * 0.045)
		if life <= 0.0:
			continue
		var velocity := velocities[i]
		var tip := velocity * (1.0 - exp(-age * 2.8)) / 2.8 + Vector3.DOWN * 4.9 * age * age
		var side := velocity.cross(view).normalized() * (0.007 + life * 0.026)
		sparks.surface_set_color(Color(1.0, 0.08, 0.01, 0.0))
		sparks.surface_add_vertex(tip - velocity * minf(age, life * (0.024 + i % 7 * 0.011)))
		sparks.surface_set_color(Color(1.0, 0.77, 0.28, life))
		sparks.surface_add_vertex(tip + side)
		sparks.surface_add_vertex(tip - side)
	sparks.surface_end()
