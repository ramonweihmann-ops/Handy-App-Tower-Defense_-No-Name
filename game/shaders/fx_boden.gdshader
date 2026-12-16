shader_type spatial;
// Bodeneffekte der Monster-Effekte (MonsterFx) auf einer flachen Scheibe:
// kind 0 = Druckwelle (Ring mit zerrissenem Rand, läuft mit progress nach außen),
// kind 1 = Brandfleck (dunkler, ausgefranster Fleck mit Glutadern, verblasst mit progress).
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

instance uniform vec4 tint : source_color = vec4(1.0, 0.6, 0.2, 1.0);
instance uniform float progress = 0.0;
instance uniform float kind = 0.0;
instance uniform float seed = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int k = 0; k < 4; k++) {
		v += a * noise(p);
		p = p * 2.07 + vec2(3.1, 1.3);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float d = length(uv);
	float ang = atan(uv.y, uv.x);
	vec2 o = vec2(seed * 13.0, seed * 7.0);
	if (kind < 0.5) {
		float p = progress;
		float r = mix(0.12, 0.95, 1.0 - pow(max(1.0 - p, 0.0001), 2.5));
		float jag = (fbm(vec2(ang * 2.5, p * 3.0) + o) - 0.5) * 0.12;
		float w = mix(0.16, 0.05, p);
		float ring = smoothstep(w, 0.0, abs(d - r + jag));
		// Staub hinter der Front
		float dust = smoothstep(r, r - 0.35, d) * smoothstep(0.0, r, d) * fbm(uv * 4.0 + o) * 0.6;
		float fade = pow(max(1.0 - p, 0.0001), 1.4);
		vec3 hot = mix(vec3(1.0, 0.97, 0.85), tint.rgb, smoothstep(0.0, 0.5, p));
		ALBEDO = mix(tint.rgb * 0.55, hot, ring);
		ALPHA = clamp((ring * 1.1 + dust) * fade * tint.a, 0.0, 1.0);
	} else {
		float n = fbm(uv * 2.6 + o);
		float spot = smoothstep(0.95, 0.35, d + (n - 0.5) * 0.7);
		float veins = smoothstep(0.08, 0.0, abs(fbm(uv * 5.0 - o) - 0.5)) * spot;
		float glow = veins * (1.0 - smoothstep(0.0, 0.55, progress)) * (0.75 + 0.25 * sin(TIME * 9.0 + d * 8.0));
		ALBEDO = mix(vec3(0.07, 0.05, 0.04), tint.rgb * 1.3, glow);
		ALPHA = clamp(spot * 0.7 * (1.0 - progress) + glow, 0.0, 1.0);
	}
}
