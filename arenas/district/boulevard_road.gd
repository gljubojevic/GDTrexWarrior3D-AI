@tool
extends "res://arenas/shared/rolling_road.gd"

# The northwest racing line follows a 20 m radius between the two straights.
const TURN_CENTER := Vector2(-58, -100)
const BANK_HEIGHT := 1.65  # Below the Sentinel's 1.85 m underside.
const RUNOUT := 28.0


static func height_at(x: float, z: float) -> float:
	# A sunken center strip leaves the rows of pillars on level shoulders.
	if x > 24 and x < 52 and absf(z) < 26:
		var shoulder := smoothstep(5, 14, absf(x - 38))
		var ramp := smoothstep(6, 26, absf(z))
		return -4.8 * (1.0 - shoulder) * (1.0 - ramp)
	var offset := TURN_CENTER - Vector2(x, z)
	if offset.x > -RUNOUT and offset.y > -RUNOUT:
		var radius := offset.max(Vector2.ZERO).length()
		var blend := smoothstep(-RUNOUT, 0, minf(offset.x, offset.y))
		return BANK_HEIGHT * smoothstep(11, 29, radius) * blend
	var ridge := smoothstep(-46, -42, x) * (1.0 - smoothstep(-34, -28, x))
	var bay := smoothstep(-34, -28, x) * (1.0 - smoothstep(-18, -14, x))
	var crest := smoothstep(7, 30, z) * (1.0 - smoothstep(30, 50, z))
	var dip := smoothstep(3, 22, z) * (1.0 - smoothstep(36, 51, z))
	return 1.65 * ridge * crest - 1.5 * bay * dip


func build(district: StaticBody3D, half: Vector2i, pavement: Material) -> void:
	# A single continuous mesh avoids seams in both the reflections and Jolt.
	# Sample the bend every two metres and keep the original warehouse grid.
	var xs := range(-half.x, -46, 2) + range(-46, -13) + range(24, 53) + [half.x]
	var zs := range(-half.y, -71, 2) + range(-26, 52) + [half.y]
	build_surface(district, pavement, xs, zs, height_at)
