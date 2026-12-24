@tool
extends Node3D

# Wing sections: span, rise, leading edge, trailing edge.
const SECTIONS := [
	Vector4(0, 0.1, -2.7, 1.6), Vector4(0.9, 0.12, -1.6, 1.45),
	Vector4(1.6, 0, -0.75, 0.95), Vector4(2.6, -0.12, -0.35, 0.76),
	Vector4(3.35, 0.05, -0.55, 0.54), Vector4(3.85, 0.42, -1.1, -0.8)
]


func _ready() -> void:
	var silver := finish(Color("ccd1d7"), 0.58)
	var black := finish(Color("202332"), 0.35)
	var orange := finish(Color("ff580c"), 0.1)
	var glass := finish(Color("193654"), 0.55)
	var plasma := finish(Color(0.15, 3.2, 4), 0)
	part(SphereMesh.new(), silver, Vector3.ZERO, Vector3(2.4, 1.0, 4.5))
	part(SphereMesh.new(), glass, Vector3(0, 0.37, -0.6), Vector3(1.16, 1.08, 2.45))
	for side in [-1, 1]:
		wing(side, silver)
		wing(side, orange, 0.55, 0.69, 0.015)
		var engine := Vector3(0.83 * side, 0, 0.52)
		part(SphereMesh.new(), silver, engine, Vector3(1.4, 1.3, 3.45))
		part(CylinderMesh.new(), black, engine + Vector3.BACK, Vector3(1.16, 1.35, 1.16))
		part(CylinderMesh.new(), plasma, engine + Vector3.BACK * 1.68, Vector3(0.8, 0.1, 0.8))
		part(CylinderMesh.new(), black, engine + Vector3.BACK * 1.75, Vector3(0.54, 0.1, 0.54))
		part(CylinderMesh.new(), plasma, engine + Vector3.BACK * 1.8, Vector3(0.4, 0.1, 0.4))
		part(BoxMesh.new(), black, Vector3(2.48 * side, -0.29, 0.11), Vector3(0.63, 0.36, 1.12))
		for i in [-1, 0, 1]:
			part(CylinderMesh.new(), orange, Vector3(2.48 * side + i * 0.18, -0.29, 0.15),
				Vector3(0.13, 1.28, 0.13))


func wing(side: int, material: Material, start := 0.0, end := 1.0, lift := 0.0) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(SECTIONS.size() - 1):
		var a: Vector4 = SECTIONS[i]
		var b: Vector4 = SECTIONS[i + 1]
		var corners := [
			Vector3(a.x * side, a.y + lift, lerpf(a.z, a.w, start)),
			Vector3(b.x * side, b.y + lift, lerpf(b.z, b.w, start)),
			Vector3(b.x * side, b.y + lift, lerpf(b.z, b.w, end)),
			Vector3(a.x * side, a.y + lift, lerpf(a.z, a.w, end))
		]
		for index in [0,1,2, 0,2,3] if side > 0 else [0,2,1, 0,3,2]:
			surface.add_vertex(corners[index])
	surface.generate_normals()
	part(surface.commit(), material, Vector3.ZERO, Vector3.ONE)


func finish(color: Color, metal: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = color
	material.metallic = metal
	material.roughness = 0.32
	if color.v > 1:
		material.emission_enabled = true
		material.emission = color
	return material


func part(mesh: Mesh, material: Material, at: Vector3, dimensions: Vector3) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = dimensions
	if mesh is CylinderMesh:
		mesh.height = 1.0
		instance.rotation.x = PI / 2
	add_child(instance)
