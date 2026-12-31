shader_type spatial;
render_mode cull_disabled;
uniform sampler2D Strands : filter_linear_mipmap;
uniform bool foundation;
varying float seed;
void vertex(){seed=fract(sin(float(VERTEX_ID/2/25))*13.21);}
void fragment(){
 vec4 hair=texture(Strands,UV);
 vec3 base=mix(vec3(.14,.079,.047),vec3(.78,.647,.445),smoothstep(.01,.42,UV.y+.12*seed));
 ALBEDO=base*hair.r*(foundation?.68:.89+.44*seed);
 ALPHA=foundation?1.:hair.a;
 ALPHA_SCISSOR_THRESHOLD=.42;
 ROUGHNESS=hair.g+.21;
 NORMAL_MAP=vec3(.5+(hair.b-.5)*.51,.5,1.);
 SPECULAR=.26;
 ANISOTROPY=.61;
 ANISOTROPY_FLOW=vec2(0.,1.);
}
