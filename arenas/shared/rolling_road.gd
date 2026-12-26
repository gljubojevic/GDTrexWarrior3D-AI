@tool
extends MeshInstance3D


# Use the same sampled surface for the visible pavement and Jolt collision.
func build_surface(district: StaticBody3D, pavement: Material, xs: Array, zs: Array,
		height_at: Callable) -> void:
	var stride := xs.size()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z: int in zs:
		for x: int in xs:
			surface.add_vertex(Vector3(x, height_at.call(x, z), z))
	for row in zs.size() - 1:
		for col in stride - 1:
			var a := row * stride + col
			for i: int in [a, a + 1, a + stride, a + 1, a + stride + 1, a + stride]:
				surface.add_index(i)
	surface.generate_normals()
	mesh = surface.commit()
	material_override = pavement
	var collider := CollisionShape3D.new()
	collider.shape = mesh.create_trimesh_shape()
	district.add_child(collider)
