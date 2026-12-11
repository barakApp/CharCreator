shader_type spatial;
// Paints a textured model by body region. Eight body regions are baked once from the bone weights:
// COLOR = bare, torso, upper_arm, forearm; CUSTOM0 = hips, thigh, calf, foot.
// region_slot[i] says which color paints region i (0 skin, 1 top, 2 bottom, 3 shoes), so clothing
// styles only change these numbers. The texture keeps its shading and line work.

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform bool use_normal = false;
uniform vec3 base_tone = vec3(0.97, 0.93, 0.84);
uniform vec3 col_skin : source_color = vec3(0.97, 0.93, 0.84);
uniform vec3 col_top : source_color = vec3(0.97, 0.93, 0.84);
uniform vec3 col_bottom : source_color = vec3(0.97, 0.93, 0.84);
uniform vec3 col_shoes : source_color = vec3(0.97, 0.93, 0.84);
uniform int region_slot[8];
uniform float edge_sharpness = 3.0;

varying vec4 regions_a;
varying vec4 regions_b;

void vertex() {
	regions_a = COLOR;
	regions_b = CUSTOM0;
}

vec3 slot_color(int s) {
	if (s == 1) return col_top;
	if (s == 2) return col_bottom;
	if (s == 3) return col_shoes;
	return col_skin;
}

void fragment() {
	vec3 t = texture(albedo_tex, UV).rgb;
	vec4 wa = pow(max(regions_a, vec4(0.0)), vec4(edge_sharpness));
	vec4 wb = pow(max(regions_b, vec4(0.0)), vec4(edge_sharpness));
	float total = max(dot(wa, vec4(1.0)) + dot(wb, vec4(1.0)), 1e-4);
	vec3 c = slot_color(region_slot[0]) * wa.x + slot_color(region_slot[1]) * wa.y
		+ slot_color(region_slot[2]) * wa.z + slot_color(region_slot[3]) * wa.w
		+ slot_color(region_slot[4]) * wb.x + slot_color(region_slot[5]) * wb.y
		+ slot_color(region_slot[6]) * wb.z + slot_color(region_slot[7]) * wb.w;
	ALBEDO = clamp(t / base_tone, vec3(0.0), vec3(1.1)) * c / total;
	if (use_normal) {
		NORMAL_MAP = texture(normal_tex, UV).rgb;
	}
	ROUGHNESS = 0.7;
	RIM = 0.25;
	RIM_TINT = 0.5;
}
