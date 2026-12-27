shader_type sky;
uniform sampler2D clouds : filter_linear, repeat_enable;
void sky() {
	vec2 uv = vec2(atan(EYEDIR.x,-EYEDIR.z)/TAU+.665,acos(EYEDIR.y)/PI);
	vec3 sky = texture(clouds,uv).rgb;
	float horizon = 1.-smoothstep(.0,.24,abs(EYEDIR.y));
	COLOR = pow(sky,vec3(.88)) * mix(vec3(.074,.168,.34),vec3(.17,.089,.129),horizon);
}
