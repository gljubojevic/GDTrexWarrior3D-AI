@tool
extends StaticBody3D

# The two straightaways run along X = +/-38. The end turns are at Z = +/-65.
const ROAD := Color("394452")
const WALL := Color("526378")
const DARK := Color("202939")
const STEEL := Color("91a1ac")
const ORANGE := Color("fe722c")
const LIGHT := Color(0.2, 3.0, 3.6)
const PINK := Color(3.0, 0.12, 1.1)
const GOLD := Color(3.0, 1.45, 0.36)
var batches: Dictionary[Color, Array] = {}


func _ready() -> void:
	block(Vector3(0, -0.5, 0), Vector3(120, 1, 176), ROAD)
	block(Vector3(0, 14, 0), Vector3(32, 28, 84), WALL)
	for sign_x in [-1, 1]:
		block(Vector3(61 * sign_x, 10, 0), Vector3(2, 20, 180), DARK)
		block(Vector3(0, 10, 89 * sign_x), Vector3(120, 20, 2), WALL)
		for z in range(-80, 81, 10):
			box(Vector3(59.6 * sign_x, 9, z), Vector3(0.8, 18, 1), WALL)
			box(Vector3(59.4 * sign_x, 1, z), Vector3(0.2, 0.22, 8), LIGHT)
			box(Vector3(16.1 * sign_x, 6, z / 2.0), Vector3(0.25, 12, 0.4), DARK)
		for z in range(-56, 57, 8):
			box(Vector3(38 * sign_x, 0.012, z), Vector3(0.25, 0.02, 4), STEEL)
		for x in range(-32, 33, 8):
			box(Vector3(x, 0.012, 65 * sign_x), Vector3(4, 0.02, 0.25), STEEL)
		for x in [-55, -21, 21, 55]:
			box(Vector3(x, 0.01, 0), Vector3(0.18, 0.02, 116), ORANGE)
		for x in [-38, 38]:
			# Striped turn markers face both travel directions.
			for i in range(-3, 4):
				box(Vector3(x + i * 2, 4, sign_x * 87.6), Vector3(1, 5, 0.3), GOLD, 0.45)
		box(Vector3(0, 1.8, sign_x * 42.2), Vector3(31, 0.22, 0.4), LIGHT)
	landing_deck()
	warehouse()
	breach()
	skyline()
	build_batches()


func landing_deck() -> void:
	# Keep the middle of the boulevard open for a lap without jumping.
	block(Vector3(-50, 1.25, 24), Vector3(14, 2.5, 22), DARK)
	box(Vector3(-50, 2.5, 24), Vector3(13.9, 0.015, 21.9), WALL)
	for side in [-1, 1]:
		box(Vector3(-50 + side * 6.8, 2.51, 24), Vector3(0.35, 0.05, 22), GOLD)
		box(Vector3(-50, 2.4, 24 + side * 11), Vector3(14, 0.2, 0.1), GOLD)
		for i in range(-2, 3):
			box(Vector3(-50 + i * 2.6, 1.1, 24 + side * 11), Vector3(0.6, 2, 0.1), ORANGE, 0.5)
	for z in [40, 42, 44]:
		box(Vector3(-50, 0.02, z), Vector3(8, 0.03, 0.4), GOLD)


func warehouse() -> void:
	for z in [-39, 3]:
		for side in [-1, 1]:
			block(Vector3(-38 + side * 16.5, 8, z), Vector3(11, 16, 2), WALL)
			box(Vector3(-38 + side * 11.1, 5, z), Vector3(0.35, 10, 2.2), LIGHT)
		block(Vector3(-38, 13, z), Vector3(22, 6, 2), DARK)
		box(Vector3(-38, 10.2, z), Vector3(22, 0.35, 2.25), GOLD)
		for face in [-1, 1]:
			label("B   /   01", Vector3(-38, 13, z + face * 1.1), face)
	for z in range(-36, 4, 6):
		block(Vector3(-38, 16, z), Vector3(44, 1, 4.8), DARK)
		box(Vector3(-38, 14, z), Vector3(44, 1, 0.7), ORANGE)
		for side in [-1, 1]:
			block(Vector3(-38 + side * 15, 7, z), Vector3(1.6, 14, 1.6), DARK)
			box(Vector3(-38 + side * 14.15, 4, z), Vector3(0.15, 5, 0.4), GOLD)


func breach() -> void:
	for z in [-22, 26]:
		for side in [-1, 1]:
			for i in range(4):
				var height: int = 7 + i * 3 + side * 2
				block(Vector3(38 + side * (11.5 + 3 * i), height * 0.5, z),
					Vector3(3, height, 4), WALL if i % 2 else STEEL)
				box(Vector3(38 + side * (11.5 + 3 * i), height + 1, z),
					Vector3(0.25, 3, 0.25), DARK, i * 0.2)
			box(Vector3(38 + side * 10.1, 2, z), Vector3(0.3, 3, 4.2), PINK)
	for side in [-1, 1]:
		for y in [9, 15, 21]:
			block(Vector3(38 + side * 16, y, 2), Vector3(12, 1, 44), WALL)
		for z in [-13, 0, 13]:
			block(Vector3(38 + side * 15, 10, z), Vector3(2, 20, 2), DARK)


func skyline() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2412
	for x in range(-156, 157, 26):
		for z in range(-182, 183, 26):
			if abs(x) < 78 and abs(z) < 104:
				continue
			var h := rng.randf_range(24, 126)
			box(Vector3(x, h/2, z), Vector3(22, h, 22), WALL if x % 3 else DARK)
			box(Vector3(x, h, z), Vector3(16, 9, 16), DARK)
			var neon := PINK if z % 3 else LIGHT
			for y in range(18, int(h), 5):
				box(Vector3(x, y, z), Vector3(22.2, 1.4, 22.2), DARK)
			box(Vector3(x, h * 0.7, z), Vector3(22.4, 0.55, 22.4), neon)
			box(Vector3(x, h * 0.72, z), Vector3(1.3, h * 0.46, 22.5), neon)


func label(value: String, at: Vector3, face: int) -> void:
	var node := Label3D.new()
	node.text = value
	node.font_size = 100
	node.pixel_size = 0.032
	node.position = at
	node.rotation.y = PI if face < 0 else 0
	add_child(node)


func block(at: Vector3, size: Vector3, color: Color) -> void:
	box(at, size, color)
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	collider.position = at
	add_child(collider)


func box(at: Vector3, size: Vector3, color: Color, tilt := 0.0) -> void:
	if not batches.has(color):
		batches[color] = []
	batches[color].append(Transform3D(Basis(Vector3.BACK, tilt) * Basis.from_scale(size), at))


func build_batches() -> void:
	for color in batches:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		if color.v > 1:
			material.emission_enabled = true
			material.emission = color
		var mesh := BoxMesh.new()
		mesh.material = material
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = mesh
		batch.instance_count = batches[color].size()
		for i in batch.instance_count:
			batch.set_instance_transform(i, batches[color][i])
		var instance := MultiMeshInstance3D.new()
		instance.multimesh = batch
		add_child(instance)
	batches.clear()
