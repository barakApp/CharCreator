shader_type spatial;
// Paints a textured model by body region. Vertex COLOR holds the region weights
// (r = skin, g = top, b = bottom, a = shoes), baked once from the bone weights.
// The texture keeps its shading and line work; its base tone is swapped for the region color.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool use_normal = false;
uniform vec3 base_tone = vec3(0.97, 0.93, 0.84);
uniform vec3 col_skin : source_color = vec3(0.97, 0.93, 0.84);
uniform vec3 col_top : source_color = vec3(0.97, 0.93, 0.84);
uniform vec3 col_bottom : source_color = vec3(0.97, 0.93, 0.84);
uniform vec3 col_shoes : source_color = vec3(0.97, 0.93, 0.84);
uniform float edge_sharpness = 3.0;

varying vec4 regions;

void vertex() {
	regions = COLOR;
}

void fragment() {
	vec3 t = texture(albedo_tex, UV).rgb;
	vec4 w = pow(max(regions, vec4(0.0)), vec4(edge_sharpness));
	w /= max(w.x + w.y + w.z + w.w, 1e-4);
	vec3 c = col_skin * w.x + col_top * w.y + col_bottom * w.z + col_shoes * w.w;
	ALBEDO = clamp(t / base_tone, vec3(0.0), vec3(1.1)) * c;
	if (use_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
	}
	ROUGHNESS = 0.7;
	RIM = 0.25;
	RIM_TINT = 0.5;
}
