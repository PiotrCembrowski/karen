shader_type spatial;
uniform vec4 tint : source_color;
uniform bool fabric = false;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float grain(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void fragment(){
 vec2 uv = fabric ? UV*vec2(520.,310.) : world.xz*450.;
 float n=grain(floor(uv));
 float pattern=sin(uv.x)*sin(uv.y);
 float wear=grain(floor(uv*.12));
 ALBEDO=tint.rgb*(.945+.055*n+.05*wear+.035*pattern);
 ROUGHNESS=(fabric?.76:.36)+n*.12;
 NORMAL_MAP=vec3(.5+.045*pattern,.5+.045*(n-.5),1.);
}
