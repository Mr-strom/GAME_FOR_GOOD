shader_type spatial;
render_mode cull_disabled;

uniform sampler2D broadcast : source_color, filter_linear;

void fragment() {
	// The 4:3 broadcast fits the CRT's wider visible opening with narrow side margins.
	vec2 uv = vec2((0.5 - UV.x) * 1.17 + 0.5, 1.0 - UV.y);
	vec3 picture = vec3(0.0);
	if (uv.x >= 0.0 && uv.x <= 1.0) {
		picture = texture(broadcast, uv).rgb;
	}
	float scan = 0.958 + 0.042 * sin(UV.y * 750.0);
	float edge = 1.0 - smoothstep(0.41, 0.80, length(UV - 0.5));
	ALBEDO = vec3(0.035, 0.047, 0.05);
	EMISSION = picture * vec3(0.75, 0.88, 0.95) * edge * scan * 0.73;
	ROUGHNESS = 0.42;
}
