shader_type spatial;
// Energieschild der Schalen-Monster und Magmapanzer des Lava-Golems (MonsterFx.ShieldBubble):
// heller Rand zum Blickwinkel (Fresnel), Wabengitter mit einzeln aufflackernden Zellen, laufende Lichtwelle,
// Einschlag-Kreise an der getroffenen Seite. lava = 1: statt Waben glühende Risse wie bei Lavagestein.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

instance uniform vec4 tint : source_color = vec4(0.45, 0.85, 1.0, 1.0);
// Stärke 0–1 (Anteil der Schale), über 1 = Aufblitzen beim Zerbrechen
instance uniform float strength = 1.0;
// Einschlag: 0 = frisch, 1 = vorbei
instance uniform float hit_t = 1.0;
instance uniform vec3 hit_dir = vec3(0.0, 0.3, 1.0);
instance uniform float lava = 0.0;

varying vec3 v_local;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec2 hash2(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}
float hex_dist(vec2 p) {
	p = abs(p);
	return max(dot(p, normalize(vec2(1.0, 1.732))), p.x);
}
// Abstand zur nächsten Risskante (Voronoi)
float cracks(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = hash2(i + g);
			vec2 r = g + o - f;
			float d = dot(r, r);
			if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
		}
	}
	return sqrt(d2) - sqrt(d1);
}

void vertex() {
	v_local = VERTEX;
}

void fragment() {
	float s = clamp(strength, 0.0, 2.0);
	float fres = pow(max(1.0 - abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0001), 2.2);
	vec3 nl = normalize(v_local);
	float back = FRONT_FACING ? 1.0 : 0.45;
	// Einschlag: Kreise laufen von der getroffenen Stelle über die Kugel
	float ang = acos(clamp(dot(nl, normalize(hit_dir)), -1.0, 1.0));
	float rip = smoothstep(0.35, 0.0, abs(ang - hit_t * 2.2)) * (1.0 - hit_t);
	float spot = smoothstep(0.9, 0.0, ang) * (1.0 - hit_t) * (1.0 - hit_t);
	vec3 c;
	float a;
	if (lava < 0.5) {
		vec2 uv = vec2(UV.x * 11.0, UV.y * 5.5);
		vec2 r = vec2(1.0, 1.732);
		vec2 h = r * 0.5;
		vec2 ga = mod(uv, r) - h;
		vec2 gb = mod(uv - h, r) - h;
		vec2 gv = dot(ga, ga) < dot(gb, gb) ? ga : gb;
		vec2 id = uv - gv;
		float edge = smoothstep(0.36, 0.47, hex_dist(gv));
		float cell = hash(id);
		float blink = smoothstep(0.82, 1.0, sin(TIME * (1.5 + cell * 2.5) + cell * 40.0));
		float wave = smoothstep(0.12, 0.0, abs(fract(nl.y * 0.5 + 0.5 - TIME * 0.45) - 0.5) - 0.38);
		// schwacher Schild flackert
		float weak = s < 0.35 ? (0.55 + 0.45 * step(0.4, noise(vec2(TIME * 14.0, cell)))) : 1.0;
		float lines = edge * (0.35 + 0.65 * fres + wave * 0.6 + rip * 2.0);
		float fill = 0.14 + blink * 0.25 + spot * 0.5;
		a = (fres * 1.3 + lines * 0.9 + fill) * weak;
		c = tint.rgb * a + vec3(0.8, 0.95, 1.0) * (rip + spot * 0.5) * 0.8;
	} else {
		vec2 uv = vec2(UV.x * 9.0, UV.y * 5.0) + vec2(0.0, -TIME * 0.15);
		float k = cracks(uv);
		float flow = noise(uv * 1.5 + vec2(TIME * 0.6, -TIME * 0.4));
		float crack = smoothstep(0.12, 0.0, k) * (0.6 + 0.8 * flow);
		float pulse = 0.75 + 0.25 * sin(TIME * 5.0 + nl.y * 4.0);
		a = (fres * 0.9 + crack * 0.9 * pulse + 0.06 + spot * 0.4 + rip * 1.2);
		c = mix(tint.rgb, vec3(1.0, 0.9, 0.45), crack * flow * 0.7 + fres * 0.3) * a;
	}
	float flash = max(s - 1.0, 0.0);
	float alpha = a * back * min(s, 1.0) * 0.9 + flash * (0.5 + fres);
	vec3 col = c / max(a, 0.001);
	col = mix(col, vec3(1.0), clamp(flash, 0.0, 1.0) * 0.7);
	ALBEDO = clamp(col, 0.0, 1.0);
	ALPHA = clamp(alpha, 0.0, 1.0);
}
