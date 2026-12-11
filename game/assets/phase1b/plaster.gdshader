shader_type spatial;

uniform sampler2D base_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float weathering = 1.0;
uniform vec4 paint_tint : source_color = vec4(1.0);
varying vec3 room_pos;
varying vec3 room_normal;

void vertex() {
	room_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	room_normal = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

void fragment() {
	vec2 p = abs(room_normal.x) > 0.5 ? room_pos.zy : room_pos.xy;
	vec2 uv = p * 0.64;
	vec3 plaster = texture(base_map, uv).rgb;
	float grime = (1.0 - smoothstep(0.05, 0.42, room_pos.y))
		* (0.32 + 0.20 * sin(p.x * 3.9) + 0.12 * sin(p.x * 11.0));
	float near_window = 1.0 - smoothstep(0.03, 0.20, abs(room_pos.z + 2.25));
	float leak = exp(-pow((room_pos.x - 0.86) * 5.4, 2.0))
		* smoothstep(0.53, 0.95, room_pos.y) * (1.0 - smoothstep(1.15, 1.52, room_pos.y));
	float seam = abs(p.x - (-1.04 + p.y * 0.084 + sin(p.y * 22.0) * 0.007));
	float crack = (1.0 - smoothstep(0.002, 0.006, seam))
		* smoothstep(1.74, 1.95, p.y) * (1.0 - smoothstep(2.33, 2.59, p.y)) * near_window;
	float flakes = smoothstep(0.27, 0.32, plaster.r) * leak * near_window;
	ALBEDO = plaster * paint_tint.rgb * (1.0 - weathering * (grime + 0.31 * leak * near_window + 0.37 * crack))
		+ vec3(0.027, 0.024, 0.012) * flakes * weathering;
	NORMAL_MAP = texture(normal_map, uv).rgb;
	NORMAL_MAP_DEPTH = 0.42;
	ROUGHNESS = texture(rough_map, uv).r;
}
