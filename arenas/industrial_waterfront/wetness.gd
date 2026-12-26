@tool
extends RefCounted

const Road = preload("res://arenas/industrial_waterfront/approach_road.gd")
# One texel per square metre. Red holds direct exposure and green holds
# water retained in depressions or carried in from a roof edge.
const HALF := Vector2i(196, 576)
var mask := Image.create_empty(HALF.x * 2, HALF.y * 2, false, Image.FORMAT_RG8)
var surfaces: Array[ShaderMaterial] = []
var pavement: Array[ShaderMaterial] = []
var impacts_active := false
var water := Vector2.ZERO


func _init() -> void:
	mask.fill(Color.RED)
	for z in range(268, 416):
		for x in range(-96, HALF.x):
			var depth := -Road.height_at(x + 0.5, z + 0.5)
			if depth > 0:
				mask.set_pixel(x + HALF.x, z + HALF.y, Color(1, smoothstep(0.5, 3, depth), 0))


func shelter(area: Rect2i) -> void:
	mask.fill_rect(Rect2i(area.position + HALF, area.size), Color.BLACK)


func runoff(drain_x: int, mouth_z: int, end_z: int) -> void:
	# A narrow channel carries water from the south eave along the west curb.
	for z in range(end_z, mouth_z):
		for x in range(drain_x - 2, drain_x + 3):
			var reach := smoothstep(end_z, mouth_z, z)
			var bank := 1.0 - smoothstep(0.4, 2.5, absf(x + 0.5 - drain_x))
			mask.set_pixel(x + HALF.x, z + HALF.y, Color(0, bank * reach, 0))


func prepare() -> void:
	var texture := ImageTexture.create_from_image(mask)
	for surface in surfaces:
		surface.set_shader_parameter("catchment", texture)


func advance(raining: bool, delta: float) -> void:
	if impacts_active != raining:
		impacts_active = raining
		for road in pavement:
			road.set_shader_parameter("raining", raining)
	var target := 1.0 if raining else 0.0
	if water == Vector2.ONE * target:
		return
	water.x = move_toward(water.x, target, delta / (4.0 if raining else 16.0))
	water.y = move_toward(water.y, target, delta / (8.0 if raining else 40.0))
	for surface in surfaces:
		surface.set_shader_parameter("water", water)


func sample(at: Vector3) -> float:
	var pixel := Vector2i(floori(at.x), floori(at.z)) + HALF
	var weights := mask.get_pixelv(pixel.clamp(Vector2i.ZERO, HALF * 2 - Vector2i.ONE))
	return maxf(weights.r * water.x, weights.g * water.y)
