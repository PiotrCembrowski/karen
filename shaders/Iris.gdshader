shader_type spatial;
uniform vec4 color : source_color;
varying vec3 p;
void vertex(){p=VERTEX*2.;}
void fragment(){
 float r=length(p.xy);
 float striation=sin(atan(p.y,p.x)*43.+r*5.);
 vec3 iris=mix(color.rgb*.7,vec3(.11,.088,.05),.24+.12*striation);
 iris*=1.-.56*smoothstep(.72,.93,r);
 ALBEDO=mix(vec3(.014,.012,.011),iris,smoothstep(.31,.43,r));
 ROUGHNESS=.23;
}
