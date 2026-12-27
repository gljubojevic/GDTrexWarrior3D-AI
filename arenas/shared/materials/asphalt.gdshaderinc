uniform sampler2D asphalt_color : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D asphalt_arm : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D asphalt_normal : hint_normal, repeat_enable, filter_linear_mipmap_anisotropic;

// A second scale softens repetition over the longer straights.
vec3 road_stone(vec2 uv) {
	return mix(texture(asphalt_color, uv).rgb, texture(asphalt_color, uv.yx * 0.53).rgb, 0.31);
}
