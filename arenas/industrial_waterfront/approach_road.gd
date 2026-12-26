@tool
extends "res://arenas/shared/rolling_road.gd"


static func height_at(x: float, z: float) -> float:
	# Leave the west run-up level. Blend between lanes before the piers.
	var hall := 1.0 - smoothstep(48, 96, absf(x))
	var quay := smoothstep(48, 96, x) * (1.0 - smoothstep(152, 196, x))
	var trough := smoothstep(312, 364, z) * (1.0 - smoothstep(364, 416, z))
	# Keep the crest below the fixed-height Sentinel's underside at 1.85 m.
	var crest := smoothstep(268, 312, z) * (1.0 - smoothstep(312, 364, z))
	var basin := smoothstep(268, 332, z) * (1.0 - smoothstep(332, 416, z))
	return hall * (1.65 * crest - 3.0 * trough) - quay * 4.0 * basin


func build(district: StaticBody3D, end: int, pavement: Material) -> void:
	var xs := [-196] + range(-96, 197, 4)
	var zs := [-end] + range(268, 417, 4) + [end]
	build_surface(district, pavement, xs, zs, height_at)
