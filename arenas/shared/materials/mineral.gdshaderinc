uniform sampler2D mineral : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mineral_arm : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D mineral_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;

vec3 masonry(vec2 uv) {
	return texture(mineral, uv).rgb * 0.78 + texture(mineral, uv.yx * 0.41).rgb * 0.22;
}
