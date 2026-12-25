extends Area3D

enum Phase { LIVE, ARMED, SPENT }

@export var blast_radius := 16.0
@export var damage := 80
@export var fuse_seconds := 1.0
var phase := Phase.LIVE
var remaining := 0.0
var glow := StandardMaterial3D.new()
var shell := Node3D.new()
var ring := MeshInstance3D.new()
var shock := MeshInstance3D.new()
var readout := Label3D.new()
var burst: Tween


func _ready() -> void:
	add_child(shell)
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color("24202c")
	for i in [-1, 0, 1]:
		var drum := CylinderMesh.new()
		drum.top_radius = 1.55 if i else 1.22
		drum.bottom_radius = drum.top_radius
		drum.height = 0.56 if i else 2.5
		drum.material = metal if i else glow
		var part := MeshInstance3D.new()
		part.mesh = drum
		part.position.y = i * 1.45
		shell.add_child(part)
	var boundary := TorusMesh.new()
	boundary.inner_radius = blast_radius - 0.24
	boundary.outer_radius = blast_radius
	boundary.material = glow
	ring.mesh = boundary
	ring.position.y = 0.1 - position.y
	add_child(ring)
	readout.position.y = 2.8
	readout.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	readout.visibility_range_begin = 16.0
	readout.font_size = 56
	readout.pixel_size = 0.024
	readout.modulate = Color("ffb64b")
	shell.add_child(readout)
	var flash := SphereMesh.new()
	flash.radius = 1.0
	flash.height = 2.0
	var light := StandardMaterial3D.new()
	light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	light.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	light.cull_mode = BaseMaterial3D.CULL_DISABLED
	light.albedo_color = Color(2.4, 0.72, 0.08, 0.21)
	flash.material = light
	shock.mesh = flash
	shock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shock)
	reset()


func reset() -> void:
	if burst:
		burst.kill()
	phase = Phase.LIVE
	collision_layer = 8
	remaining = 0.0
	shock.hide()
	shell.show()
	ring.show()
	readout.text = "CELL   /   %dm" % blast_radius
	glow.albedo_color = Color(2.4, 0.68, 0.03)


func arm() -> void:
	if phase != Phase.LIVE:
		return
	phase = Phase.ARMED
	collision_layer = 0
	remaining = fuse_seconds


func tick(delta: float) -> bool:
	if phase != Phase.ARMED:
		return false
	remaining = maxf(0, remaining - delta)
	readout.text = "BLAST   %.1f" % remaining
	glow.albedo_color = Color(4, 0.8, 0.04) * (0.7 + 0.5 * cos(remaining * 26))
	if remaining > 0:
		return false
	phase = Phase.SPENT
	shell.hide()
	ring.hide()
	shock.scale = Vector3.ONE
	shock.transparency = 0
	shock.show()
	burst = create_tween()
	burst.tween_property(shock, "scale", Vector3.ONE * blast_radius, 0.28)
	burst.parallel().tween_property(shock, "transparency", 1.0, 0.38)
	burst.tween_callback(shock.hide)
	return true


func reaches(point: Vector3) -> bool:
	if position.distance_to(point) > blast_radius:
		return false
	var ray := PhysicsRayQueryParameters3D.create(position, point, 1)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
