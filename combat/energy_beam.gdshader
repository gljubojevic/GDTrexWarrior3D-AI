shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;

// Stretch the sphere backwards from the swept collision point.
instance uniform float trail_length = 0.1;
varying vec3 local_point;
varying vec3 eye;

void vertex() {
	float tail = .5 - VERTEX.y * .5;
	VERTEX = vec3(VERTEX.xz * .85, trail_length * tail);
	local_point = VERTEX;
	eye = (inverse(MODELVIEW_MATRIX) * vec4(0., 0., 0., 1.)).xyz;
}

void fragment() {
	// Measure the closest approach of the viewing ray to the luminous axis.
	// This keeps the core continuous even when the shot is coming toward us.
	vec3 ray = normalize(local_point - eye);
	float t = -dot(local_point.xy, ray.xy) / max(dot(ray.xy, ray.xy), .00001);
	float along = clamp(local_point.z + ray.z * t, .055 * trail_length, .94 * trail_length);
	vec3 offset = local_point - vec3(0., 0., along);
	float radius = length(cross(offset, ray));
	float tail = along / trail_length;
	float core = 1. - smoothstep(.055, .145, radius);
	float glow = exp(-5.3 * radius) * (1. - smoothstep(.18, .42, radius));
	ALBEDO = vec3(5., .14, .035) * glow + vec3(6., 2.5, 1.) * core;
	ALPHA = 1. - smoothstep(.16, .95, tail);
}
