extends Node3D

const CYAN := Color(0.06, 2.8, 3.2)
const OFF := Color("36475b")

@export var radius := 6.0
@export var recharge := 50
@export var cooldown_seconds := 12.0
var remaining := 0.0
var occupied := false
var lights := StandardMaterial3D.new()
var readout := Label3D.new()


func _ready() -> void:
	lights.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var base := CylinderMesh.new()
	base.top_radius = radius
	base.bottom_radius = radius
	base.height = 0.1
	var plate := StandardMaterial3D.new()
	plate.albedo_color = Color("101e32")
	base.material = plate
	add_mesh(base, Vector3.ZERO)
	for size in [radius - 0.2, radius - 1.0]:
		var ring := TorusMesh.new()
		ring.outer_radius = size
		ring.inner_radius = size - 0.25
		ring.material = lights
		add_mesh(ring, Vector3.UP * 0.11)
	for row in [-2, 0, 2]:
		for side in [-1, 1]:
			var bar := BoxMesh.new()
			bar.size = Vector3(3.2, 0.08, 0.54)
			bar.material = lights
			add_mesh(bar, Vector3(side * 1.4, 0.1, row)).rotation.y = -side * 0.45
	readout.position.y = 4.8
	readout.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	readout.visibility_range_begin = 16.0
	readout.font_size = 56
	readout.pixel_size = 0.021
	add_child(readout)
	reset()


func add_mesh(mesh: Mesh, at: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = at
	add_child(part)
	return part


func reset() -> void:
	remaining = 0.0
	occupied = false
	refresh()


func refresh() -> void:
	lights.albedo_color = CYAN if remaining <= 0 else OFF
	readout.modulate = Color("79fffb") if remaining <= 0 else Color("c1cbd9")
	readout.text = "+ SHIELD" if remaining <= 0 else "PAD   %02ds" % ceili(remaining)


func collect(at: Vector3, missing: int, delta: float) -> int:
	var seconds := ceili(remaining)
	remaining = maxf(0, remaining - delta)
	if ceili(remaining) != seconds:
		refresh()
	var offset := at - position
	var inside := Vector2(offset.x, offset.z).length() <= radius and offset.y < 3.0
	var entered := inside and not occupied
	occupied = inside
	if entered and remaining <= 0 and missing > 0:
		remaining = cooldown_seconds
		refresh()
		return mini(missing, recharge)
	return 0
