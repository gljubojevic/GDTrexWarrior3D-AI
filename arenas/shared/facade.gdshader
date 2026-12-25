shader_type spatial;
render_mode world_vertex_coords;
uniform vec3 cladding : source_color;
varying vec3 pos;

void vertex() {
	pos = VERTEX;
}

float hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.x+v.y)*v.z);
}

void fragment() {
	vec2 grid = vec2(pos.x+pos.z,pos.y) / vec2(1.6,2.7);
	vec2 cell = fract(grid);
	float seed = hash(floor(grid));
	float seam = step(.018,cell.x)*step(.024,cell.y);
	ALBEDO = cladding * (.46 + seed*.28) * (.44+.56*seam);
	ROUGHNESS = .47;
	METALLIC = .33;
	if (pos.y > 16.4 && cell.y > .18 && cell.y < .78 && cell.x > .085) {
		ALBEDO *= .18;
		ROUGHNESS = .18;
		float blind = .7 + .3*step(.5,fract(grid.y*10.));
		EMISSION = mix(vec3(.28,.65,1.),vec3(1.,.55,.21),step(.88,seed))
			* smoothstep(.62,1.,seed) * blind * .87;
	}
}
