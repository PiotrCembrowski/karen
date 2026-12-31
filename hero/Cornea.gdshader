shader_type spatial;
render_mode cull_disabled,blend_add,unshaded;
void fragment(){
 vec3 n=FRONT_FACING?NORMAL:-NORMAL;
 vec3 refl=reflect(-VIEW,n);
 float fresnel=pow(1.-clamp(dot(n,VIEW),0.,1.),4.);
 float key=smoothstep(.979,.986,dot(refl,normalize(vec3(.48,.52,1.))));
 float fill=smoothstep(.991,.997,dot(refl,normalize(vec3(-.72,.44,.67))));
 ALBEDO=vec3(.95,.97,1.)*(.72*key+.35*fill+.08*fresnel+.025*smoothstep(.2,.8,refl.y));
 ALPHA=.87;
}
