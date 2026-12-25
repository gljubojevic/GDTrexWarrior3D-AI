shader_type spatial;
render_mode fog_disabled;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform vec3 paint : source_color;
uniform float metal;
uniform float finish;
uniform bool weave;
varying vec3 local;
varying vec3 axis;

void vertex() {
	local = VERTEX;
	axis = abs(NORMAL);
}

void fragment() {
	// Object-space texture coordinates remain attached during banking.
	vec2 p = axis.y > max(axis.x,axis.z) ? local.xz : (axis.x > axis.z ? local.zy : local.xy);
	float fleck = texture(grain,p*2.9).r;
	float brush = texture(grain,p*vec2(.34,5.6)).r;
	float patina = texture(grain,p*.47).r;
	float finish_noise = mix(fleck,brush,metal);
	float tone = .77 + .25*patina + .22*finish_noise;
	if (weave) {
		vec2 uv = vec2(p.x+p.y,p.x-p.y) * 195.;
		float thread = mod(floor(uv.x)+floor(uv.y),2.);
		float fiber = mix(fract(uv.x),fract(uv.y),thread);
		tone *= 1.0 + (.54*sin(fiber*3.14159) + thread*.27 - .4) *
			(1.0-smoothstep(.35,1.,length(fwidth(uv))));
	}
	ALBEDO = paint * tone;
	ROUGHNESS = clamp(finish + (finish_noise-.5)*.24 + (patina-.5)*.12,.13,.86);
	METALLIC = metal;
}
