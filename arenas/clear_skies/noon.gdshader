shader_type sky;
uniform sampler2D clouds : filter_linear, repeat_enable;
void sky() {
	// Match the panorama sun to the existing -58° pitch and -48° yaw.
	float az = atan(EYEDIR.x, -EYEDIR.z) + radians(132.);
	float elevation = asin(EYEDIR.y);
	float vertical = elevation > 0. ? elevation * (48. / 58.) : elevation;
	vec2 uv = vec2(1218. / 2048. + az / TAU, .5 - vertical / PI);
	vec3 sky = texture(clouds, uv).rgb;
	COLOR = min(sky * vec3(.38,.57,.85), vec3(7.));
}
