shader_type canvas_item;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform float openness = 0.0;
uniform float softness = 1.0;
void fragment() {
	vec2 p=UV-vec2(.5);
	float lid=abs(p.y)+.16*p.x*p.x;
	float reveal=1.0-smoothstep(openness*.78-.045,openness*.78+.025,lid);
	vec3 room=textureLod(screen_texture,SCREEN_UV,softness*2.0).rgb;
	COLOR=vec4(room*reveal,1.0);
}
