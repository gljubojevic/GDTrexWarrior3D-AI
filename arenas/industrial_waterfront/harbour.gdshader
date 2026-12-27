shader_type spatial;
render_mode world_vertex_coords;
uniform sampler2D grain : repeat_enable;
varying vec2 location;

void vertex() {
	location = VERTEX.xz;
}

void fragment() {
	vec2 p = location * vec2(.021,.071);
	float swell = texture(grain,p + TIME * vec2(.021,.014)).r;
	float wake = texture(grain,p * vec2(.81,2.1) - TIME * vec2(.01,.045)).r;
	vec2 waves = vec2(swell,wake)-.5;
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX)*vec3(waves.x,0.,waves.y)*.37);
	ALBEDO = vec3(.005,.031,.044) * (.62 + wake * .6);
	ROUGHNESS = .08 + .1 * swell;
	METALLIC = .35;
}
