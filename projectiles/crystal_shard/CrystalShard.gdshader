
shader_type spatial;

uniform vec4 core_color : source_color = vec4(1.0, 0.95, 1.0, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.0, 0.65, 1.0);

uniform float fresnel_power = 2.5;
uniform float edge_strength = 2.0;
uniform float core_strength = 1.5;

void fragment() {
    float fresnel = pow(
        1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0),
        fresnel_power
    );

    ALBEDO = mix(
        core_color.rgb,
        edge_color.rgb,
        fresnel
    );

    EMISSION = core_color.rgb * core_strength
        + edge_color.rgb * fresnel * edge_strength;

    ROUGHNESS = 0.3;
}
