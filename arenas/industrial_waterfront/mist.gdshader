shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool steam;
varying float phase;

void vertex() {
	// Face the eye and preserve each particle's scale and position.
	float scale = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = mat4(vec4(scale,0,0,0), vec4(0,scale,0,0),
		vec4(0,0,scale,0), MODELVIEW_MATRIX[3]);
	phase = INSTANCE_CUSTOM.y;
}

void fragment() {
	vec2 p = UV - 0.5;
	float edge = 1.0 - smoothstep(0.04, 0.49, length(p));
	float fade = COLOR.a * smoothstep(1.0, 4.0, -VERTEX.z);
	if (steam) {
		vec2 uv = p * 0.115 + vec2(0.0, phase * 0.18 + TIME * 0.027);
		float billow = texture(grain, uv).r * 0.74 + texture(grain, uv * 2.8).r * 0.26;
		ALBEDO = mix(vec3(.48,.59,.72), vec3(.91,.73,.52), phase);
		ALPHA = fade * edge * smoothstep(.29, .72, billow) * .17;
	} else {
		ALBEDO = vec3(2.1, 1.42, .78);
		ALPHA = fade * edge * .66 * (1.0 - smoothstep(28., 64., -VERTEX.z));
	}
}
