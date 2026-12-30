shader_type spatial;
uniform vec4 skin:source_color;
uniform sampler2D lip_mask;
uniform float age;
uniform float makeup;
uniform vec4 expression;
varying float front;
float patch_at(vec2 p,vec2 size){vec2 q=p/size;return exp(-dot(q,q));}
void vertex(){front=smoothstep(.02,.068,-VERTEX.z);}
void fragment(){
 vec2 a=vec2(abs(UV2.x),UV2.y);
 float noise=fract(sin(dot(floor(UV2*440.),vec2(23.13,78.19)))*11715.);
 float lips=texture(lip_mask,UV).r;
 float ao=mix(.56,1.,COLOR.r);
 vec3 col=skin.rgb*(.97+.052*noise)*ao;
 float blush=patch_at(a-vec2(.435,-.187),vec2(.212,.108))*front;
 col*=vec3(1.+.02*blush,1.-.08*blush,1.-.06*blush);
 float socket=patch_at(a-vec2(.307,.045),vec2(.186,.107))*front;
 col*=vec3(1.-.115*socket,1.-.172*socket,1.-.155*socket);
 float u=(a.x-.326)/.214;
 float hairline=.173+.032*u-.047*u*u;
 float brow=patch_at(vec2(0.,a.y-hairline),vec2(1.,.021-.006*clamp(u,-1.,1.)))*(1.-smoothstep(.72,1.08,abs(u)));
 col*=1.-brow*front*(.42+.22*noise);
 col*=1.-front*age*.115*pow(max(0.,cos(UV2.y*86.+a.x*a.x*4.)),6.)*patch_at(a-vec2(0,.41),vec2(.4,.12))*(1.+expression.x);
 col=mix(col,col*vec3(.74,.52-.17*makeup,.57-.12*makeup),lips);
 float fold = patch_at(vec2(a.x-.18+(a.y+.46)*.51,a.y+.46),vec2(.021,.108));
 col*=1.-age*.21*fold*front;
 float softbox = clamp(dot(NORMAL, normalize(vec3(-.62,.65,.55))),0.,1.);
 col*=.83+.39*softbox;
 col*=1.-.26*front*patch_at(a-vec2(.324,.06),vec2(.158,.033));
 ALBEDO=col;
 ROUGHNESS=.62+noise*.09-.25*lips;
}
