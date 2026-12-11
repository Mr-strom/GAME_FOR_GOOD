shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

void fragment() {
	vec2 p = UV;
	vec3 sky = mix(vec3(0.63, 0.73, 0.76), vec3(0.97, 0.84, 0.62), p.y);
	// Out-of-focus adjacent masonry, read through old glass.
	float roof = 0.57 - 0.17 * smoothstep(0.35, 0.365, p.x) + 0.12 * smoothstep(0.76, 0.78, p.x);
	float facade = smoothstep(roof - 0.011, roof + 0.011, p.y);
	float window_bay = smoothstep(.14, .26, fract(p.x * 6.0)) * (1.0 - smoothstep(.63, .76, fract(p.x * 6.0)));
	float openings = window_bay * smoothstep(.076, .091, p.y - roof)
		* (1.0 - smoothstep(.24, .255, p.y - roof));
	vec3 wall = vec3(0.57, 0.51, 0.40) - vec3(0.16, 0.13, 0.10) * openings;
	ALBEDO = mix(sky, wall, facade) * (0.98 - 0.14 * pow(abs(p.x - 0.5) * 2.0, 3.0));
}
