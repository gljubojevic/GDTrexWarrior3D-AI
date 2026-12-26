// Planar mapping in local metres for rigid, unit-scale meshes without UVs.
uniform bool use_maps = false;
uniform bool bay_details = true;
uniform float tile_metres : hint_range(0.1, 10.0) = 1.0;
uniform float normal_strength : hint_range(0.0, 2.0) = 0.6;
uniform sampler2D base_map : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D normal_map : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D arm_map : repeat_enable, filter_linear_mipmap_anisotropic;

struct Scan {
	vec3 color;
	vec3 arm;
	vec3 slope;
};

Scan read_scan(vec2 plane, vec3 axis) {
	// Texture V increases down the image. OpenGL normal green points up.
	vec2 uv = plane * vec2(1.0, -1.0) / tile_metres;
	vec2 tilt = (texture(normal_map, uv).rg * 2.0 - 1.0) * normal_strength;
	vec3 slope = axis.y > max(axis.x, axis.z) ? vec3(tilt.x, 0.0, tilt.y) :
			(axis.x > axis.z ? vec3(0.0, tilt.y, tilt.x) : vec3(tilt, 0.0));
	return Scan(texture(base_map, uv).rgb, texture(arm_map, uv).rgb, slope);
}
