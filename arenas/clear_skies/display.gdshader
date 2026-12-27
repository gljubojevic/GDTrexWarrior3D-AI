shader_type spatial;
render_mode unshaded;
uniform sampler2D poster : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 ink : source_color;
void fragment() {
	// Follow the oblique edges of the original Rain Market display.
	vec2 p = vec2(.15 + UV.x*.84, .013 + .585 * UV.y + .059 * UV.x);
	float value = texture(poster,p).r;
	if (ink.g > ink.r) {
		// The opposite board traces a skyline instead of repeating the portrait.
		vec2 cell = UV * vec2(23.,17.);
		float roof = .15 + .54 * fract(sin(floor(cell.x)*53.7)*744.93);
		float tower = step(roof,UV.y) * step(.09,fract(cell.x));
		float glass = step(.36,fract(cell.y)) * step(.22,fract(cell.x*3.));
		value = .065 + tower * (.25 + glass*.49) + .36 * step(.964,UV.y);
	}
	vec2 panel = fract(UV * vec2(12.,6.));
	float gap = smoothstep(.0,.034,min(panel.x,panel.y));
	float scan = 1. - .21 * step(.74,fract(UV.y * 110.)) * (1.-smoothstep(.004,.012,fwidth(UV.y)));
	ALBEDO = vec3(.012,.009,.021) + ink * value * 1.7 * mix(.2,1.,gap) * scan;
}
