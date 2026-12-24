shader_type spatial;
render_mode cull_disabled;
uniform vec4 deep_color : source_color = vec4(0.12,0.34,0.37,1.0);
uniform vec4 shallow_color : source_color = vec4(0.47,0.72,0.69,1.0);
void fragment() {
    vec2 p = UV * 18.0;
    float a = sin(p.x*2.1 + p.y*1.3 + TIME*0.78);
    float b = sin(p.y*3.2 - p.x*1.1 + TIME*0.61);
    float c = sin(p.x*4.1 + p.y*3.7 - TIME*0.45);
    float waves = (a+b+c)/3.0;
    float shine = pow(max(0.0,waves),8.0)*0.22;
    float edge = smoothstep(0.32,0.5,length(UV-vec2(0.5)));
    ALBEDO = mix(deep_color.rgb,shallow_color.rgb,clamp(0.22+waves*0.16+edge*0.35,0.0,1.0))+shine;
    METALLIC = 0.12;
    ROUGHNESS = 0.24;
    NORMAL_MAP = vec3(0.5+a*0.055,0.5+b*0.055,1.0);
}
