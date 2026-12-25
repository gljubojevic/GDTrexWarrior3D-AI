shader_type spatial;
render_mode world_vertex_coords;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 world;
varying vec3 axis;

void vertex() {
	world = VERTEX;
	axis = abs(NORMAL);
}

void fragment() {
	vec2 plane = axis.y > max(axis.x,axis.z) ? world.xz : (axis.z > axis.x ? world.xy : world.zy);
	vec2 uv = plane / vec2(5.2, 2.6);
	uv.x += floor(uv.y) * 0.5;
	vec2 panel = abs(fract(uv) - .5);
	float seam = smoothstep(.47, .5, max(panel.x,panel.y));
	float salt = texture(grain, plane * .05).r;
	float plate = texture(grain, floor(uv) * .075).r;
	float paint = step(.67,plate);
	ALBEDO = mix(vec3(.038,.054,.072), vec3(.24,.25,.24),plate)
		* (.58 + salt*.62) * (1.-.72*seam);
	METALLIC = mix(.76,.12,paint);
	ROUGHNESS = .25 + salt*.36;
}
