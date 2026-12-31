shader_type spatial;
uniform float pupil=.36;
uniform float handed=1.;
varying vec3 local;
void vertex(){local=VERTEX*1000.;}
void fragment(){
 vec2 p=local.xy/6.;
 float r=length(p);
 float a=atan(p.y,p.x)+handed;
 float line=sin(a*147.+3.*sin(a*19.)+4.*r)+.6*sin(a*253.+5.*r)+.53*cos(a*82.-8.*r);
 vec3 iris=mix(vec3(.38,.235,.127),vec3(.24,.284,.182),smoothstep(.38,.75,r));
 iris*=.85+.14*line+.13*sin(42.*r+line);
 iris*=1.-.78*smoothstep(.81,.985,r);
 iris=mix(vec3(.002,.001,.001),iris,smoothstep(pupil-.02,pupil+.016,r));
 float vessel=pow(max(0.,cos(17.*a+sin(11.*r+a*4.)+.4*sin(a*50.))),31.)*smoothstep(1.35,2.4,r);
 vec3 white=mix(vec3(.55,.53,.51),vec3(.42,.215,.185),smoothstep(1.14,2.65,r)+.42*vessel);
 ALBEDO=mix(iris,white,smoothstep(.98,1.04,r))*smoothstep(-6.,2.,local.z);
 ALBEDO*=.73+.27*smoothstep(-.7,-.15,-p.y);
 EMISSION=iris*.34*(1.-smoothstep(.93,1.,r));
 ROUGHNESS=.29;
 SPECULAR=.35;
}
