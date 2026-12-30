shader_type spatial;
render_mode cull_disabled;
uniform vec4 tint:source_color;
void fragment(){
 float t=UV.x*536.+25.*sin(3.*UV.y+UV.x*5.)+sin(UV.y*5.+UV.x*32.)*.35;
 float fiber=.036*sin(t)+.058*sin(3.13*t)+.05*cos(.183*t);
 ALBEDO=tint.rgb*(.42+.65*smoothstep(0.,.6,UV.y)+fiber);
 ALBEDO*=.91+.14*cos(t*.093);
 ROUGHNESS=.51+fiber*.55;
}
