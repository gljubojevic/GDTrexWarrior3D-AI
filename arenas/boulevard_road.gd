@tool
extends MeshInstance3D

# Both lanes blend into the flat cross street, deck approach and warehouse.
static func height_at(x: float, z: float) -> float:
	var ridge := smoothstep(-46, -42, x) * (1.0 - smoothstep(-34, -28, x))
	var bay := smoothstep(-34, -28, x) * (1.0 - smoothstep(-18, -14, x))
	var crest := smoothstep(7, 30, z) * (1.0 - smoothstep(30, 50, z))
	var dip := smoothstep(3, 22, z) * (1.0 - smoothstep(36, 51, z))
	return 1.65 * ridge * crest - 1.5 * bay * dip


func build(district: StaticBody3D, half: Vector2i, pavement: Material) -> void:
	# A single continuous mesh avoids seams in both the reflections and Jolt.
	# Outside the approach only the boundary vertices are needed.
	var xs := [-half.x] + range(-46, -13) + [half.x]
	var zs := [-half.y] + range(3, 52) + [half.y]
	var stride := xs.size()
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z: int in zs:
		for x: int in xs:
			surface.add_vertex(Vector3(x, height_at(x, z), z))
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
