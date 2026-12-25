shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled;

uniform sampler2D scenery : hint_screen_texture, filter_linear, repeat_disable;

vec3 hash(vec2 p) {
	vec3 v = fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v += dot(v,v.yzx + 33.33);
	return fract((v.xxy+v.yzz)*v.zyx);
}

vec4 beads(vec2 uv, float count, float density) {
	vec2 p = uv * vec2(1.778,1.) * count;
	vec3 random = hash(floor(p));
	vec2 q = fract(p) - .5 + (random.xy-.5)*.51;
	q.x += q.y * .28;
	q.y *= .68;
	float radius = (.05+.105*random.x) * step(random.z,density);
	if(radius == 0.) return vec4(0.);
	float d = length(q);
	float mask = 1.-smoothstep(radius-.024,radius+.014,d);
	vec2 normal = q/max(.04,radius);
	float glint = pow(max(0.,1.-length(normal-vec2(-.33,.4))),4.);
	return vec4(normal,glint,mask);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float side = abs(uv.x-.5)*2.;
	if (uv.y > .812 - smoothstep(.83,1.,side)*.055) discard;
	float edge = max(side, max(1.-uv.y*.64, uv.y * 1.16 + side * .06));
	float density = smoothstep(.86,1.04,edge) * (.045+side*.105);
	if(density < .002) discard;
	vec4 drop = beads(uv, 32., density);
	vec4 mist = beads(uv, 65., density*.25);
	if(mist.a>drop.a) drop=mist;
	vec3 sky = texture(scenery,uv+drop.xy*.013).rgb;
	ALBEDO = sky*.52 + vec3(.55,.75,1.)*(drop.z*3.2 + smoothstep(.63,1.,length(drop.xy))*.24);
	ALPHA = drop.a*.84;
}
