shader_type spatial;
render_mode cull_disabled, unshaded, blend_mix, depth_draw_opaque;
void fragment() {
    float flow = sin(UV.x*165.0 + sin(UV.y*17.0 - TIME*3.6)*1.7);
    float ribbons = sin(UV.x*43.0 + UV.y*9.0 - TIME*2.9);
    float water = 0.55 + flow*0.11 + ribbons*0.12;
    float edge = smoothstep(0.0,0.13,UV.x)*smoothstep(0.0,0.13,1.0-UV.x);
    ALBEDO = mix(vec3(0.42,0.68,0.76),vec3(0.95,0.98,1.0),water);
    ALPHA = edge*0.83;
}
