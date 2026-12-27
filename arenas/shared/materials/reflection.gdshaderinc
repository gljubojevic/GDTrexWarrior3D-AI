// Project the lamp onto the ground along the reflected viewing ray.
// The long axis is rougher so lamps outside screen-space coverage leave broken streaks.
float glint(vec3 point, vec3 eye, vec3 lamp, float radius) {
	vec2 ray = point.xz - eye.xz;
	float distance_to_eye = max(length(ray), 0.01);
	vec2 along = ray / distance_to_eye;
	vec2 target = lamp.xz - eye.xz;
	float ratio = max(eye.y - point.y, 0.01) / max(eye.y + lamp.y - 2.0 * point.y, 0.01);
	vec2 delta = target * ratio - ray;
	vec2 ellipse = vec2(dot(delta, along) * .21, dot(delta, vec2(-along.y, along.x)));
	float falloff = dot(ellipse, ellipse) / (radius * radius);
	return 1.0 / (1.0 + falloff * falloff);
}
