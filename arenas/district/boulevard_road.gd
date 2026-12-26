@tool
extends "res://arenas/shared/rolling_road.gd"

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
	build_surface(district, pavement, xs, zs, height_at)
