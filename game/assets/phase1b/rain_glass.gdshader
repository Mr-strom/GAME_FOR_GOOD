shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform sampler2D city : source_color, filter_linear_mipmap, repeat_disable;

float hash(float n) { return fract(sin(n * 91.345) * 13543.6); }

void fragment() {
	vec2 uv = UV;
	vec2 panes = vec2(uv.x * 115.0, uv.y * 2.0);
	float id = floor(panes.x);
	float seed = hash(id);
	float travel = fract(uv.y + hash(id + 31.0) - TIME * (0.13 + seed * 0.45));
	float strand = (1.0 - smoothstep(0.035, 0.16, abs(fract(panes.x) - 0.5)))
		* smoothstep(0.1, 0.18, travel) * (1.0 - smoothstep(0.19, 0.32, travel))
		* step(0.63, seed);
	vec3 street = texture(city, vec2(0.12 + uv.x * 0.76, .07 + uv.y * .82) + vec2(strand * .005, 0.0)).rgb;
	vec3 mist = vec3(0.23, 0.32, 0.39);
	float frost = 0.20 + pow(abs(uv.x - 0.5) * 2.0, 4.0) * 0.26;
	ALBEDO = mix(street * vec3(.51, .66, .76), mist, frost) + strand * vec3(.10,.13,.16);
}
