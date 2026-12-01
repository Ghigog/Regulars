shader_type canvas_item;
// Tilt-shift as a lens does it on a photo of a model: blur grows with screen
// distance from a sharp region. The region is the room's box (floor and wall
// tops) projected to the screen, so the room stays sharp and the street and
// backdrop soften. It does not depend on scene depth, so nothing blurs "by object".
uniform sampler2D screen : hint_screen_texture, filter_linear, repeat_disable;
uniform vec2 room[8];           // convex hull of the room on screen, in SCREEN_UV, in order
uniform int room_count = 0;     // points used in room; 0 means no region (all blurred)
uniform float margin = 0.012;   // fully sharp this far outside the walls, as a fraction of screen height
uniform float falloff = 0.2;    // distance over which the blur reaches full strength
uniform float radius = 0.007;   // full blur radius, as a fraction of screen height

// Distance (in screen heights) from p to the hull; 0 inside.
float room_distance(vec2 p, float aspect) {
	vec2 q = vec2(p.x * aspect, p.y);
	float best = 1e5;
	int side = 0;
	bool inside = true;
	for (int i = 0; i < 8; i++) {
		if (i >= room_count) { break; }
		vec2 a = vec2(room[i].x * aspect, room[i].y);
		int j = i + 1 < room_count ? i + 1 : 0;
		vec2 b = vec2(room[j].x * aspect, room[j].y);
		vec2 e = b - a;
		float c = e.x * (q.y - a.y) - e.y * (q.x - a.x);
		if (c < 0.0) { inside = false; }
		float t = clamp(dot(q - a, e) / max(dot(e, e), 1e-9), 0.0, 1.0);
		best = min(best, length(q - a - e * t));
	}
	return inside ? 0.0 : best;
}

void fragment() {
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float d = room_count > 0 ? room_distance(SCREEN_UV, aspect) : 1e3;
	float k = smoothstep(margin, margin + falloff, d);
	vec3 base = texture(screen, SCREEN_UV).rgb;
	if (k <= 0.001) {
		COLOR = vec4(base, 1.0);
	} else {
		vec2 px = vec2(SCREEN_PIXEL_SIZE.x / SCREEN_PIXEL_SIZE.y, 1.0) * radius * k;
		vec3 sum = base;
		float total = 1.0;
		for (int i = 1; i <= 32; i++) {   // golden-angle disc
			float fi = float(i);
			float r = sqrt(fi / 32.0);
			float a = fi * 2.39996;
			sum += texture(screen, SCREEN_UV + vec2(cos(a), sin(a)) * r * px).rgb;
			total += 1.0;
		}
		COLOR = vec4(sum / total, 1.0);
	}
}
