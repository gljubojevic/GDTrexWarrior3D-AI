shader_type sky;
uniform sampler2D clouds : filter_linear, repeat_enable;
uniform vec3 sun_direction;

void sky() {
	// Wasteland Clouds has its brightest point at (1228,468) of 2048x1024.
	float az = atan(EYEDIR.x, -EYEDIR.z) - atan(sun_direction.x, -sun_direction.z);
	float elevation = asin(EYEDIR.y) - asin(sun_direction.y);
	vec2 uv = vec2(1228.,468.) / vec2(2048.,1024.) + vec2(az / TAU, -elevation / PI);
	vec3 sky = texture(clouds, uv).rgb;
	float horizon = 1. - smoothstep(.015,.38,abs(EYEDIR.y));
	vec3 grade = mix(vec3(.15,.19,.32),vec3(.25,.113,.065),horizon);
	vec3 mapped = min(pow(sky,vec3(.72)) * grade,vec3(4.,2.,.84));
	float sun = max(dot(EYEDIR,sun_direction),0.);
	COLOR = mapped + vec3(1.,.51,.19) * (pow(sun,60.)*.25 + pow(sun,750.)*1.35);
}
