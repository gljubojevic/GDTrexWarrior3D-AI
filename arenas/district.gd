@tool
extends StaticBody3D

# The map and pursuit grid use the same metre coordinates as the colliders.
const HALF := Vector2i(96, 144)
const MAP_CENTER := Vector2(-140, 184)
const DEPOTS := [
	Rect2(-65, -44, 5, 88), Rect2(60, -44, 5, 88),
	Rect2(-64, -102, 14, 22), Rect2(50, -102, 14, 22),
	Rect2(-64, 80, 14, 22), Rect2(50, 80, 14, 22),
	Rect2(-18, -102, 36, 22), Rect2(-18, 80, 36, 22)
]
const CONCRETE := Color("928d84")
const ROAD := Color("394452")
const WALL := Color("526378")
const DARK := Color("202939")
const STEEL := Color("91a1ac")
const ORANGE := Color("fe722c")
const LIGHT := Color(0.16, 1.58, 1.92)
const PINK := Color(1.82, 0.12, 0.99)
const GOLD := Color(1.86, 1.14, 0.38)
var grain := NoiseTexture2D.new()
var batches: Dictionary[Color, Array] = {}


func _ready() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.075
	grain.noise = noise
	grain.seamless = true
	block(Vector3(0, -0.5, 0), Vector3(HALF.x * 2, 1, HALF.y * 2), ROAD)
	block(Vector3(0, 14, 0), Vector3(32, 28, 84), WALL)
	for sign_x in [-1, 1]:
		block(Vector3((HALF.x + 1) * sign_x, 10, 0), Vector3(2, 20, HALF.y * 2 + 4), DARK)
		block(Vector3(0, 10, (HALF.y + 1) * sign_x), Vector3(HALF.x * 2, 20, 2), WALL)
		for z in range(-40, 41, 10):
			box(Vector3(59.6 * sign_x, 9, z), Vector3(0.8, 18, 1), WALL)
			box(Vector3(59.4 * sign_x, 1, z), Vector3(0.2, 0.22, 8), LIGHT)
		for z in range(-80, 81, 10):
			box(Vector3(16.1 * sign_x, 6, z / 2.0), Vector3(0.25, 12, 0.4), DARK)
		for z in range(-56, 57, 8):
			box(Vector3(38 * sign_x, 0.012, z), Vector3(0.25, 0.02, 4), STEEL)
		for x in range(-32, 33, 8):
			box(Vector3(x, 0.012, 65 * sign_x), Vector3(4, 0.02, 0.25), STEEL)
		for x in [-78, -38, 38, 78]:
			# Striped turn markers face both travel directions.
			for i in range(-3, 4):
				box(Vector3(x + i * 2, 4, sign_x * (HALF.y - 0.4)), Vector3(1, 5, 0.3), GOLD, 0.45)
		box(Vector3(0, 1.8, sign_x * 42.2), Vector3(31, 0.22, 0.4), LIGHT)
	for x in [-55, -21, 21, 55]:
		box(Vector3(x, 0.01, 0), Vector3(0.18, 0.02, 116), ORANGE)
	freight_loop()
	landing_deck()
	warehouse()
	boulevard()
	breach()
	skyline()
	build_batches()


func freight_loop() -> void:
	# Leave cross streets at Z = ±65 between the depots and the original loop.
	for lot: Rect2 in DEPOTS:
		var center := lot.get_center()
		var height := 24.0 if lot.size.x > 20 else 18.0
		block(Vector3(center.x, height / 2, center.y), Vector3(lot.size.x, height, lot.size.y), WALL)
		var accent := LIGHT if center.x < 0 else PINK
		for side in [-1, 1]:
			var edge: float = center.y + side * lot.size.y * 0.5
			box(Vector3(center.x, 8, edge), Vector3(lot.size.x, 0.22, 0.4), accent)
			if lot.size.x >= 14:
				label("C   /   02", Vector3(center.x, 5, edge + side * 0.16), side)
			var x: float = center.x + side * lot.size.x * 0.5
			box(Vector3(x, 2, center.y), Vector3(0.35, 0.18, lot.size.y), accent)
			for i in range(2, int(lot.size.y), 6):
				box(Vector3(x, 5, lot.position.y + i), Vector3(0.55, 10, 0.65), DARK)
	for side in [-1, 1]:
		for z in range(-112, 113, 8):
			box(Vector3(78 * side, 0.012, z), Vector3(0.25, 0.02, 4), STEEL)
			box(Vector3(95.7 * side, 4, z), Vector3(0.5, 0.26, 7.5), LIGHT)
		# Wall recesses and marker lights give a sense of speed on the long runs.
		for z in range(-120, 121, 16):
			var x: float = side * 95.75
			box(Vector3(x, 8, z), Vector3(0.8, 16, 1.5), DARK)
			box(Vector3(x - side * 0.44, 8, z), Vector3(0.12, 12, 0.28), PINK)
			for y in range(6, 11):
				box(Vector3(x, y, z + 8), Vector3(0.6, 0.48, 13), DARK)
		for x in range(-72, 73, 8):
			box(Vector3(x, 9, side * 143.8), Vector3(7.5, 0.2, 0.4), LIGHT)
			box(Vector3(x, 13, side * 143.8), Vector3(0.45, 10, 0.55), DARK)
			box(Vector3(x, 0.012, 120 * side), Vector3(4, 0.02, 0.25), STEEL)
		for z in [-42, 0, 42]:
			block(Vector3(80.5 * side, 15, z), Vector3(31, 4, 4), DARK)
			for face in [-1, 1]:
				box(Vector3(80.5 * side, 13, z + face * 2), Vector3(31, 0.18, 0.28), GOLD)
				var sign_text := "MID   /   02"
				if z != 0:
					sign_text = "EXPRESS" if z * face > 0 else "EXIT   /   03"
				label(sign_text, Vector3(80.5 * side, 15, z + face * 2.1), face)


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
			label("B / 01", Vector3(-38, 13, z + face * 1.1), face)
	for z in range(-36, 4, 6):
		block(Vector3(-38, 16, z), Vector3(44, 1, 4.8), DARK)
		box(Vector3(-38, 14, z), Vector3(44, 1, 0.7), ORANGE)
		for side in [-1, 1]:
			block(Vector3(-38 + side * 15, 7, z), Vector3(1.6, 14, 1.6), DARK)
			box(Vector3(-38 + side * 14.15, 4, z), Vector3(0.15, 5, 0.4), GOLD)


func breach() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 603
	for z in [-22, 26]:
		for side in [-1, 1]:
			for i in 4:
				var height: int = 7 + i * 3 + side * 2
				var x: float = 38 + side * (11.5 + 3 * i)
				block(Vector3(x, height * 0.5, z), Vector3(3, height, 4), CONCRETE)
				# Broken caps and exposed reinforcement sit above the solid wall.
				for j in 5:
					var offset := rng.randf_range(-1, 1)
					box(Vector3(x + offset, height + 0.6, z + rng.randf_range(-1.6, 1.6)),
						Vector3(0.09, rng.randf_range(1.7, 3.8), 0.09), DARK, rng.randf_range(-0.45, 0.45))
				for face in [-1, 1]:
					var front: float = z + face * 2
					box(Vector3(x, height, front - face * 0.72), Vector3(2.45, 0.84, 1.6),
						CONCRETE, rng.randf_range(-0.4, 0.4))
					for j in 6:
						box(Vector3(x + rng.randf_range(-1, 1), rng.randf_range(0.05, 0.46), front),
							Vector3(rng.randf_range(0.3, 1.1), 0.6, 0.9), CONCRETE, rng.randf_range(-1, 1))
					if i == 1:
						box(Vector3(x, 4, front), Vector3(2.6, 6, 0.24), DARK)
						for j in 4:
							box(Vector3(x, 2.4 + j, front + face * 0.14),
								Vector3(1.7, 0.34, 0.14), GOLD, -side * 0.43)
			for i in 3:
				box(Vector3(38 + side * 10, 2 + i * 0.55, z), Vector3(0.22, 0.19, 4.2), PINK)
			pool(Vector3(38 + side * 9, 3.8, z), Color("ff427e"), 9, 8)
	for side in [-1, 1]:
		for y in [9, 15, 21]:
			block(Vector3(38 + side * 16, y, 2), Vector3(12, 1, 44), CONCRETE)
			for z in range(-19, 24, 3):
				var x: float = 38 + side * 10
				box(Vector3(x, y, z), Vector3(0.4, rng.randf_range(0.4, 1.25), 2.65),
					CONCRETE, rng.randf_range(-0.4, 0.4))
				box(Vector3(x, y + 0.8, z), Vector3(0.08, 2, 0.08), DARK, rng.randf_range(-0.8, 0.8))
				if rng.randf() > 0.56:
					box(Vector3(x + side, y - 0.54, z), Vector3(1.75, 0.14, 0.28), GOLD)
		for z in [-13, 0, 13]:
			var x: float = 38 + side * 15
			block(Vector3(x, 10, z), Vector3(2, 20, 2), DARK)
			for y in [8, 14, 20]:
				box(Vector3(x, y, z), Vector3(9, 0.52, 0.62), STEEL)
				box(Vector3(x - side * 1.9, y - 1.5, z), Vector3(0.32, 4.1, 0.42), ORANGE, side * 0.76)
			box(Vector3(x - side, 4, z), Vector3(0.18, 4.2, 0.3), PINK)
			pool(Vector3(x - side * 3, 6, z), Color("ffc083"), 12, 15)


func skyline() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2412
	for x in range(-182, 183, 26):
		for z in range(-234, 235, 26):
			if abs(x) < HALF.x + 12 and abs(z) < HALF.y + 12:
				continue
			var h := rng.randf_range(24, 126)
			box(Vector3(x, h/2, z), Vector3(22, h, 22), WALL if x % 3 else DARK)
			box(Vector3(x, h, z), Vector3(16, 9, 16), DARK)
			var neon := PINK if z % 3 else LIGHT
			for y in range(18, int(h), 5):
				box(Vector3(x, y, z), Vector3(22.2, 1.4, 22.2), DARK)
			box(Vector3(x, h * 0.7, z), Vector3(22.4, 0.24, 22.4), neon)
			box(Vector3(x, h * 0.72, z), Vector3(0.52, h * 0.46, 22.5), neon)


func label(value: String, at: Vector3, face: int) -> void:
	var node := Label3D.new()
	node.text = value
	node.modulate = Color(1.7, 2.2, 2.5)
	node.line_spacing = -24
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
		var mesh := BoxMesh.new()
		mesh.material = finish(color)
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


func finish(color: Color) -> Material:
	if color == ROAD or color == CONCRETE:
		var surface := ShaderMaterial.new()
		if color == ROAD:
			surface.shader = preload("res://arenas/pavement.gdshader")
		else:
			surface.shader = preload("res://arenas/concrete.gdshader")
		surface.set_shader_parameter("grain", grain)
		return surface
	if color == WALL or color == DARK:
		var facade := ShaderMaterial.new()
		facade.shader = preload("res://arenas/facade.gdshader")
		facade.set_shader_parameter("cladding", color)
		return facade
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	if color.v > 1:
		material.emission_enabled = true
		material.emission = color
	return material


func pool(at: Vector3, color: Color, radius: float, power: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.light_energy = power
	lamp.omni_range = radius
	lamp.position = at
	add_child(lamp)


func boulevard() -> void:
	for side in [-1, 1]:
		var x: float = -38 + side * 21.6
		for z in range(10, 41, 10):
			box(Vector3(x, 8, z), Vector3(0.65, 16, 1.4), DARK)
			box(Vector3(x - side * 0.36, 9, z), Vector3(0.1, 11, 0.13), LIGHT)
			for y in [4, 4.5, 15]:
				box(Vector3(x, y, z - 5), Vector3(0.8, 0.25, 10), STEEL)
		for y in [5, 8]:
			box(Vector3(x, y, 22), Vector3(0.95, 0.1, 36), PINK)
		# Projecting vertical signs over the street.
		for z in [12, 36]:
			var sign_x: float = x - side * 2.4
			var neon := LIGHT if (z == 12) == (side < 0) else PINK
			box(Vector3(sign_x, 15, z), Vector3(5, 16, 0.7), DARK)
			box(Vector3(sign_x + side * 2.2, 15, z), Vector3(0.16, 15.6, 0.8), neon)
			for i in 3:
				box(Vector3(sign_x, 9 + i * 0.43, z), Vector3(3.1, 0.22, 0.85), neon)
			label("A\nX\nI\nS", Vector3(sign_x, 16, z + 0.4), 1)
			var tint := Color("19ceff") if neon == LIGHT else Color("ff1480")
			pool(Vector3(sign_x, 5, z + 1), tint, 14, 14)
		for z in [-39, 3]:
			for face in [-1, 1]:
				var front: float = z + face * 1.2
				var post: float = -38 + side * 16
				box(Vector3(post, 5, front), Vector3(8, 9, 0.4), DARK)
				for i in 14:
					box(Vector3(post, 1 + i * 0.59, front + face * 0.22),
						Vector3(7.5, 0.12, 0.12), WALL)
				for i in 4:
					box(Vector3(-38 + side * (6.6 + i), 13, front),
						Vector3(0.47, 2.3, 0.18), LIGHT, side * 0.48)
				box(Vector3(post, 10.1, front), Vector3(7, 0.15, 0.45), GOLD)
			pool(Vector3(-38 + side * 10, 4, z + 2), Color("27cdff"), 10, 13)
		for z in range(-36, 4, 6):
			box(Vector3(-38 + side * 12, 11.6, z), Vector3(0.45, 6.4, 0.6), STEEL, side * 0.78)
			box(Vector3(-38 + side * 6, 13.4, z), Vector3(6, 0.12, 0.6), GOLD)
			box(Vector3(-38 + side * 14, 7, z), Vector3(0.2, 0.16, 6), GOLD)
			pool(Vector3(-38 + side * 11, 5, z), Color("ff8937"), 12, 10)
