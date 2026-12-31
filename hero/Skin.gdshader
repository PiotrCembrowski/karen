shader_type spatial;
uniform sampler2D Complexion : source_color,filter_linear_mipmap;
uniform sampler2D Dermis : filter_linear_mipmap;
uniform sampler2D Depth : filter_linear_mipmap;
uniform sampler2D SkinNormal : filter_linear_mipmap;
uniform sampler2D Pores : filter_linear_mipmap;
uniform sampler2D Contraction : filter_linear_mipmap;
uniform sampler2D CreaseZones : filter_linear_mipmap;
uniform sampler2D MouthZones : filter_linear_mipmap;
uniform vec4 upper;
uniform vec3 lower;
void fragment(){
 vec4 derm=texture(Dermis,UV);
 vec3 depth=texture(Depth,UV).rgb;
 float crease=clamp(dot(texture(CreaseZones,UV),upper)+dot(texture(MouthZones,UV).rgb,lower),0.,1.);
 vec3 col=texture(Complexion,UV).rgb;
 float lip=smoothstep(.04,.91,COLOR.r);
 col=mix(col,vec3(dot(col,vec3(.27,.58,.15))),.15);
 col=mix(col,col*vec3(.7,.47,.54),lip);
 vec2 slope=texture(SkinNormal,UV).xy-.5;
 slope+=(texture(Pores,UV*vec2(4.,2.)).xy-.5)*(.21+.21*depth.b);
 slope+=(texture(Contraction,UV).xy-.5)*(.12+crease*.86);
 NORMAL_MAP=vec3(.5+slope,1.);
 ALBEDO=col*mix(.56,1.,derm.r)*mix(.7,1.,depth.g);
 AO=derm.r;
 ROUGHNESS=derm.g+.055-.22*lip-.045*depth.b;
 SPECULAR=.24+.36*derm.a;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 SSS_STRENGTH=.075+.18*derm.b;
 SSS_TRANSMITTANCE_COLOR=vec4(.9,.26,.12,1.);
 SSS_TRANSMITTANCE_DEPTH=.001+.003*(1.-depth.r);
#endif
}
