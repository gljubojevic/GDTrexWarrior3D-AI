shader_type spatial;
render_mode unshaded;

uniform vec3 ink : source_color;
uniform float aspect;

void fragment() {
	vec2 p = (UV - vec2(0.54, 0.5)) * vec2(aspect, 1.0);
	float radius = length(p);
	float edge = max(fwidth(radius), 0.002);
	float disk = 1.0 - smoothstep(0.35 - edge, 0.35 + edge, radius);
	float band = p.y + p.x * 0.32;
	float rings = abs(length(vec2(p.x, band * 5.0)) - 0.79);
	float orbit = 1.0 - smoothstep(0.04, 0.04 + fwidth(rings), rings);
	float stripes = smoothstep(-0.4, 0.2, sin(69.0 * band));
	float surface = mix(0.18 + stripes * 0.46, 1.0, smoothstep(-0.08, 0.16, -band));
	float mark = max(orbit, disk * surface * smoothstep(0.025, 0.04, abs(band)));
	float glow = 0.04 + 0.22 * exp(-3.0 * radius);
	ALBEDO = vec3(0.012, 0.008, 0.035) + ink * (glow + 1.65 * mark);
}
