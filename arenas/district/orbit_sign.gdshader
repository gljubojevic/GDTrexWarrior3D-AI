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
	// Dark joints between the LED modules and backlit service graphics.
	vec2 grid = UV * vec2(12., 5.);
	vec2 gap = min(fract(grid), 1.0 - fract(grid));
	float joint = smoothstep(.0, .029, min(gap.x, gap.y));
	float scan = 1.0 - 0.24 * smoothstep(.2,.8,sin(UV.y * 530.)) * (1.-smoothstep(.004,.012,fwidth(UV.y)));
	float edge_print = step(.87,UV.x) * step(.63, UV.y) * step(.57,fract(UV.y * 32.));
	float meter = step(UV.x,.08) * step(.29,UV.y) * step(UV.y,.7) * step(.64,fract(UV.y*24.));
	vec3 diode = ink * (glow + 1.65 * mark + .36 * (meter + edge_print));
	ALBEDO = vec3(.008,.009,.016) + diode * mix(.26, 1., joint) * scan;
}
