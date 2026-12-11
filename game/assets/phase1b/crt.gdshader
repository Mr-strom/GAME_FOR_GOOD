shader_type spatial;
render_mode cull_disabled;

void fragment() {
	float scan = 0.87 + 0.13 * sin(UV.y * 710.0);
	float roll = exp(-pow((UV.y - fract(TIME * 0.19)) * 14.0, 2.0));
	float image = 0.58 + 0.14 * sin(UV.x * 10.0 + sin(UV.y * 11.0)) + 0.11 * sin(UV.y * 21.0);
	float vignette = 1.0 - smoothstep(0.32, 0.79, length((UV - 0.5) * vec2(1.1, .88)));
	float signal = scan * image * vignette + .055 * roll;
	ALBEDO = vec3(.045, .072, .076);
	EMISSION = vec3(.16, .29, .32) * signal;
	ROUGHNESS = .28;
}
