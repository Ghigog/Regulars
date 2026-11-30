shader_type spatial;
render_mode unshaded, cull_front, world_vertex_coords, shadows_disabled, fog_disabled;
// The ink line: each solid drawn again, slightly swollen and inside out, so a
// thin dark rim shows around it. Tinted by the surface so it never reads black.
uniform vec3 albedo : source_color = vec3(1.0);
uniform float width = 0.011;
// A warning line: when set (alpha above 0) it replaces the surface tint.
uniform vec4 line_color : source_color = vec4(0.0);

void vertex() {
	// Lathed meshes carry a smooth push direction in CUSTOM0 (their NORMAL is
	// split at crisp rims, which would tear the hull); others use NORMAL.
	vec3 push = NORMAL;
	if (dot(CUSTOM0.xyz, CUSTOM0.xyz) > 0.25) {
		push = normalize(MODEL_NORMAL_MATRIX * CUSTOM0.xyz);
	}
	VERTEX += push * width;
}

void fragment() {
	if (line_color.a > 0.0) {
		ALBEDO = line_color.rgb;
	} else {
		ALBEDO = mix(vec3(0.24, 0.16, 0.12), albedo * 0.5, 0.6);
	}
}
