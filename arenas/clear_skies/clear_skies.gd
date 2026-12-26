@tool
extends "res://arenas/shared/arena_base.gd"

const Road = preload("res://arenas/shared/rolling_road.gd")
const DECK := 12.0
const BEND := 166.0
const HALL := 52.0
const BLUE := Color("146387")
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
			var height := 42 + posmod(z * 5 + side * 37, 82)
			box(Vector3((145 + posmod(z, 37)) * side, height * 0.5, z), Vector3(42, height, 31), WALL if z % 80 else DARK)
		for x in range(-90, 110, 36):
			box(Vector3(x, 35, side * 304), Vector3(28, 70 + posmod(x, 58), 34), WALL)
		for i in range(-3, 4):
			chevron(Vector3(i * 7, 15, side * 259.8), side)
	for z in [-118, -24, 90]:
		box(Vector3(0, 36, z), Vector3(44, 96, 36), WALL)
	build_hall()
	build_batches()


func obstacle(at: Vector3, dimensions: Vector3, color: Color) -> void:
	block(at, dimensions, color)
	var footprint := Vector2(dimensions.x, dimensions.z)
	map_blocks.append(Rect2(Vector2(at.x, at.z) - footprint / 2, footprint))


func chevron(at: Vector3, side: int) -> void:
	for half in [-1, 1]:
		box(at + Vector3(0, 0.9 * half, 0), Vector3(3.2, 0.64, 0.14), GOLD, side * half * 0.68)


func build_hall() -> void:
	# 36 m wide by 14 m high through both portals.
	for x in [-91, -39]:
		obstacle(Vector3(x, 7, 0), Vector3(18 if x == -91 else 14, 14, 104), BLUE)
	block(Vector3(-66, 16, 0), Vector3(68, 4, 104), CONCRETE)
	for z in range(-48, 49, 16):
		truss(-64, 12.5, z, 9)
		for side: int in [-1, 1]:
			var x := -64 + 18 * side
			box(Vector3(x, 6, z), Vector3(0.5, 12, 1), STEEL)
			box(Vector3(x - side * 0.3, 3, z), Vector3(0.2, 0.55, 10), LIGHT)
			box(Vector3(x - side * 6, 13.8, z + 2), Vector3(7, 0.14, 0.6), WORKLIGHT)
	for side: int in [-1, 1]:
		var z := side * HALL
		box(Vector3(-64, 15.9, z), Vector3(40, 3.8, 0.4), ORANGE)
		for x in [-83, -45]:
			box(Vector3(x, 7, z), Vector3(2, 14, 0.5), CHALK)
			for y in range(1, 14, 3):
				box(Vector3(x, y, z + side * 0.3), Vector3(2, 1.2, 0.15), ORANGE)
		var sign := Label3D.new()
		sign.text = "01    /    FREIGHT"
		sign.font_size = 128
		sign.pixel_size = 0.022
		sign.outline_size = 0
		sign.modulate = DARK
		sign.position = Vector3(-64, 16, z + side * 0.3)
		sign.rotation.y = PI if side < 0 else 0.0
		add_child(sign)
