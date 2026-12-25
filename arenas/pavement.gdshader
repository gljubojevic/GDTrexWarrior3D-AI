shader_type spatial;
render_mode world_vertex_coords;

uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool terminal = false;
varying vec2 road;

void vertex() {
	road = VERTEX.xz;
}

void fragment() {
	float grit = texture(grain, road * vec2(.15, .41)).r;
	float aggregate = texture(grain, road * 1.6).r;
	float wear = texture(grain, road * .076).r;
	float pools = texture(grain, road * vec2(.014, .022)).r;
	float wet = smoothstep(.44, .56, pools * .7 + wear * .3 + (grit - .5) * .12);
	vec2 edge = abs(fract(road / vec2(5., 8.)) - .5);
	float joint = smoothstep(.493, .499, max(edge.x, edge.y));
	float paint = step(abs(abs(abs(road.x)-38.)-8.), .095);
	paint *= 1.-step(58.,abs(road.y));
	float express = abs(abs(road.x)-78.);
	paint += step(abs(express-9.),.14) * (1.-step(111.,abs(road.y)));
	// Markings share the road mesh so they follow the crest and sunken bay.
	if (road.x < -16. && road.y > 0. && road.y < 55.) {
		float offset = min(abs(road.x + 38.), abs(road.x + 24.));
		paint = max(paint, step(abs(offset - 5.2), .105));
		paint += step(offset, .13) * step(.54, fract(road.y / 8.));
		paint += step(abs(offset - 4.7), .13) * step(.57, fract((road.y + road.x) * .65));
	}
	if (terminal) {
		float d = abs(road.x);
		paint = step(abs(d-44.), .25) + step(d,.22)*step(.45,fract(road.y/16.));
		float ring = length(road - vec2(0.,300. * sign(road.y)));
		paint = max(paint, step(abs(ring-82.),0.48));
		paint += step(abs(d-47.),1.8)*step(.6,fract((road.y+d)/5.));
		paint = min(1.,paint);
	}
	paint *= smoothstep(.32, .55, mix(grit, aggregate, .55));
	vec3 asphalt = mix(vec3(.051,.059,.067), vec3(.014,.019,.027), wet);
	ALBEDO = mix(asphalt, vec3(.40,.39,.33), paint)
		* (.33 + grit * .7 + aggregate * .54) * (1. - .55 * joint);
	ROUGHNESS = mix(.62,.085,wet) + grit * .075;
	METALLIC = .22;
	vec2 ripple = vec2(grit,texture(grain,road*.26).r) - .5;
	NORMAL = normalize(NORMAL + vec3(ripple.x,0.,ripple.y) * mix(.26, .07, wet));
}
