@tool
extends "res://arenas/shared/arena_base.gd"

const Road = preload("res://arenas/shared/rolling_road.gd")
const DECK := 12.0
const BEND := 166.0
const HALL := 52.0
const ROOF := 16.0
const TRUSS_Y := ROOF - 1.5
const SHUTTER := Color("455260")
const BLUE := Color("263c4a")
const CHALK := Color("dce5e6")


func _init() -> void:
	super(2)
	drone_ground_height = height_at


static func height_at(x: float, z: float) -> float:
	# The two grades meet under the central island.
	return DECK if x > 0 else DECK * smoothstep(HALL, BEND, absf(z))


func _ready() -> void:
	prepare_grain()
	var road := Road.new()
	add_child(road)
	road.build_surface(self, surface_material(preload("res://arenas/clear_skies/asphalt.gdshader")),
		[-102, -32, 32, 102], range(-264, 265, 2), height_at)
	# Retaining walls leave both ends open for a 64 m radius turn.
	obstacle(Vector3(0, 6, 0), Vector3(64, 22, 332), CONCRETE)
	for side: int in [-1, 1]:
		obstacle(Vector3(102 * side, 7, 0), Vector3(4, 22, 528), CONCRETE)
		obstacle(Vector3(0, 7, 262 * side), Vector3(200, 22, 4), CONCRETE)
		for z in range(-240, 260, 40):
			tower(Vector3((143 + posmod(z, 41)) * side, 0, z), 42 + posmod(z * 5 + side * 37, 82))
		for x in range(-90, 110, 36):
			tower(Vector3(x, 0, side * 304), 52 + posmod(x * 3, 83))
		for i in range(-4, 5):
			chevron(Vector3(i * 7, 15, side * 259.8), side)
		for z in range(-256, 257, 8):
			box(Vector3(101 * side, 19, z), Vector3(0.16, 2, 0.16), IRON)
		box(Vector3(101 * side, 20, 0), Vector3(0.18, 0.18, 518), STEEL)
		for x: int in [-88, 88]:
			beacon(Vector3(x, 94, side * 275), side)
	for z in [-118, -24, 90]:
		tower(Vector3(0, 0, z), 84 + posmod(z, 47))
	build_hall()
	build_batches()


func finish(color: Color) -> Material:
	if color == CONCRETE:
		return surface_material(preload("res://arenas/clear_skies/retaining_wall.gdshader"))
	if color == WALL or color == DARK:
		var glazing := ShaderMaterial.new()
		glazing.shader = preload("res://arenas/clear_skies/glazing.gdshader")
		glazing.set_shader_parameter("tint", color)
		return glazing
	return super.finish(color)


func tower(at: Vector3, height: int) -> void:
	var width := 21 + height % 10
	var glass := WALL if height % 3 else DARK
	box(at + Vector3.UP * height * 0.5, Vector3(width, height, 28), glass)
	box(at + Vector3.UP * (height + 4), Vector3(width - 6, 8, 21), BLUE)
	for side: int in [-1, 1]:
		var rib := at + Vector3(side * (width * 0.5 - 1), height * 0.5, 0)
		box(rib, Vector3(1.3, height + 4, 29), STEEL)
		box(rib + Vector3.UP * (height * 0.5 - 6), Vector3(1.5, 10, 29.2), LIGHT if height % 2 else PINK)
	for level in range(25, height, 28):
		box(at + Vector3.UP * level, Vector3(width + 0.5, 1.4, 28.5), IRON)
	if height % 2:
		box(at + Vector3.UP * (height + 14), Vector3(0.7, 16, 0.7), STEEL)
		box(at + Vector3.UP * (height + 22), Vector3(1, 1, 1), PINK)


func beacon(at: Vector3, side: int) -> void:
	var tint := PINK if at.x < 0 else LIGHT
	box(at, Vector3(23, 35, 3), BLUE)
	for x in [-10, 10]:
		box(at + Vector3(x, 0, -side * 1.6), Vector3(0.45, 31, 0.22), tint)
		box(at + Vector3(x, -55, 0), Vector3(1.6, 78, 1.6), IRON)
	for i in 3:
		for half in [-1, 1]:
			box(at + Vector3(side * (6 - i * 6), half * 5, -side * 1.6), Vector3(12.4, 2, 0.2), tint, side * half * 0.96)


func obstacle(at: Vector3, dimensions: Vector3, color: Color) -> void:
	block(at, dimensions, color)
	var footprint := Vector2(dimensions.x, dimensions.z)
	map_blocks.append(Rect2(Vector2(at.x, at.z) - footprint / 2, footprint))


func chevron(at: Vector3, side: int) -> void:
	for half in [-1, 1]:
		box(at + Vector3(0, 0.9 * half, 0), Vector3(3.2, 0.64, 0.14), GOLD, side * half * 0.68)


func build_hall() -> void:
	# 36 m wide by 16 m high through both portals.
	for x in [-91, -39]:
		obstacle(Vector3(x, ROOF / 2, 0), Vector3(18 if x == -91 else 14, ROOF, 104), BLUE)
	# Roof slots between trusses admit strips of direct sunlight.
	for z in range(-48, 49, 16):
		block(Vector3(-66, ROOF + 2, z), Vector3(68, 4, 8), CONCRETE)
		truss(-64, TRUSS_Y, z, 9)
		for side: int in [-1, 1]:
			var x := -64 + 18 * side
			box(Vector3(x + side * 0.25, ROOF / 2, z), Vector3(0.5, ROOF, 1.3), STEEL)
			box(Vector3(x - side * 0.22, 3, z), Vector3(0.15, 0.16, 12), LIGHT)
			box(Vector3(x - side * 6, ROOF - 0.2, z + 2), Vector3(7, 0.14, 0.6), WORKLIGHT)
		if z < 48:
			for x in range(-80, -45, 4):
				box(Vector3(x, ROOF + 1, z + 8), Vector3(0.26, 0.6, 8), IRON)
			for side: int in [-1, 1]:
				var x := -64 + side * 17.94
				box(Vector3(x, 6, z + 8), Vector3(0.15, 9, 12), IRON)
				for y in range(2, 11):
					box(Vector3(x - side * 0.1, y, z + 8), Vector3(0.12, 0.88, 11.6), SHUTTER)
				box(Vector3(x - side * 0.2, 11, z + 8), Vector3(0.16, 0.28, 11.6), WORKLIGHT)
	for side: int in [-1, 1]:
		build_portal(side)


func build_portal(side: int) -> void:
	var z := side * HALL
	box(Vector3(-64, ROOF + 2, z), Vector3(41, 4, 0.8), IRON)
	box(Vector3(-64, ROOF + 2, z + side * 0.46), Vector3(31, 3.2, 0.2), ORANGE)
	for x in range(-98, -32, 4):
		box(Vector3(x, ROOF + 5.3, z), Vector3(0.16, 2.6, 0.16), IRON)
	box(Vector3(-66, ROOF + 6.6, z), Vector3(68, 0.16, 0.16), IRON)
	for edge: int in [-1, 1]:
		var x := -64 + edge * 19
		box(Vector3(x, ROOF / 2, z), Vector3(2, ROOF, 0.8), CHALK)
		for y in range(1, 16, 3):
			box(Vector3(x, y, z + side * 0.45), Vector3(2, 1.2, 0.15), ORANGE)
		for i in 3:
			box(Vector3(x - edge * (i + 1), ROOF + 2, z + side * 0.55), Vector3(0.5, 2, 0.15), WORKLIGHT, edge * 0.38)
		var wing := x + edge * 6
		box(Vector3(wing, ROOF / 2, z), Vector3(10, ROOF, 0.75), CONCRETE)
		box(Vector3(wing, 8, z + side * 0.4), Vector3(8, 8, 0.24), IRON)
		for i in 10:
			box(Vector3(wing, 5 + i * 0.68, z + side * 0.65), Vector3(7.5, 0.3, 0.52), BLUE)
		box(Vector3(wing, 12.5, z + side * 0.6), Vector3(8, 0.32, 0.28), LIGHT)
	var sign := Label3D.new()
	sign.text = "01    /    FREIGHT"
	sign.font_size = 128
	sign.pixel_size = 0.022
	sign.outline_size = 0
	sign.modulate = DARK
	sign.position = Vector3(-64, ROOF + 2, z + side * 0.6)
	sign.rotation.y = PI if side < 0 else 0.0
	add_child(sign)
