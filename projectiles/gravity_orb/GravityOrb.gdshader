shader_type spatial;


render_mode blend_mix, cull_back;

uniform vec4 core_color : source_color = vec4(0.025, 0.005, 0.06, 1.0);

uniform vec4 energy_color : source_color = vec4(0.35, 0.08, 0.9, 1.0);
uniform vec4 glow_color : source_color = vec4(0.15, 0.65, 1.0, 1.0);

uniform float rotation_speed = 1.5;
uniform float swirl_strength = 10.0;
uniform float glow_strength = 10.;
uniform float pulse_speed = 20.0;

void fragment() {
    vec2 uv = UV;

    // corrientes de enrgia giratorias
    float distortion = sin(
        uv.y * 12. + TIME * rotation_speed 
    ) * swirl_strength;

    float flow = sin (
        uv.x * 25. + distortion - TIME * rotation_speed * 2.
    );

    float bands = smoothstep(1. , .9, flow * .5 + .5);

    // freshnel brillo bordes
    float fresnel = pow(
        1. - max(dot(normalize(NORMAL), normalize(VIEW)), 0.),
        2.5
    );

    // pulso energia
    float pulse = .8 + sin(TIME * pulse_speed) * .1;

    vec3 energy = mix(
        energy_color.rgb,
        glow_color.rgb,
        bands
    );

    ALBEDO = mix(core_color.rgb, energy, bands* .6);

    EMISSION = (
        energy * bands * 1.5 + glow_color.rgb * fresnel * glow_strength 
    )* pulse;

    ALPHA = .9;

}