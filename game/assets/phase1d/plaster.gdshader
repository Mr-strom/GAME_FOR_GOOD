shader_type spatial;
uniform sampler2D base_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_map : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float weathering = 1.0;
uniform vec4 paint_tint : source_color = vec4(1.0);
varying vec3 position_world;
varying vec3 facing;
void vertex() {
	position_world = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz;
	facing = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
float noise(vec2 p) {
	vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);
}
void fragment() {
	vec2 p = abs(facing.x)>.5 ? position_world.zy : position_world.xy;
	vec2 uv=p*.63;
	float grain=noise(p*45.0);
	float damp = pow(noise(p*3.3),3.0);
	float base_dirt=(1.0-smoothstep(.05,.42,position_world.y))*.20;
	float window_wall=1.0-smoothstep(.03,.16,abs(position_world.z+2.25));
	float under_sill=(1.0-smoothstep(1.12,1.30,position_world.y))*smoothstep(.14,.56,position_world.y);
	float streak=exp(-pow((position_world.x-.91)*4.0,2.0))*under_sill*window_wall;
	float upper_leak = exp(-pow((position_world.x-.94)*2.8,2.0)) * exp(-pow((position_world.y-1.4)*2.0,2.0))*window_wall;
	float peeling=smoothstep(.48,.76,noise(p*9.0)+.22*noise(p*33.0));
	float edge = 1.07 + .002*sin(p.x*137.0) + .002*grain;
	float lower=1.0-smoothstep(edge,edge+.004,position_world.y);
	vec3 chalk=texture(base_map,uv).rgb*paint_tint.rgb;
	vec3 lower_paint=mix(vec3(.22,.26,.21),vec3(.30,.36,.28),1.0-weathering);
	vec3 paint=mix(chalk,lower_paint,lower);
	float scratch=(1.0-smoothstep(.001,.003,abs(p.x-(-1.02+p.y*.13+sin(p.y*29.0)*.009))))
		*smoothstep(1.8,2.0,p.y)*(1.0-smoothstep(2.44,2.6,p.y))*window_wall;
	ALBEDO=paint*(1.0-weathering*(upper_leak*peeling*.35+base_dirt+streak*(.1+.40*damp)+scratch*.38));
	NORMAL_MAP=texture(normal_map,uv).rgb;
	NORMAL_MAP_DEPTH=.18;
	ROUGHNESS=clamp(mix(.92,.77,lower) + (texture(rough_map,uv).r-.5)*.12, .6, 1.0);
}
