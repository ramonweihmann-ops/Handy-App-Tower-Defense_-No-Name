shader_type spatial;
// Feuer- und Rauchwolken der Monster-Effekte (MonsterFx): Teilchen-Billboard mit bewegtem Rauschen statt runder
// Kugel. Ausgefranster Rand, innen Ballen mit Licht oben und Schatten unten, mit dem Alter frisst sich die Wolke
// von innen auf. Farbe und Deckkraft aus der Farbrampe der Teilchen (COLOR), Alter aus INSTANCE_CUSTOM.y,
// eigener Zufallswert je Teilchen aus INSTANCE_CUSTOM.z (anim_offset).
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

// 1 = Feuerkern: dichte Stellen glühen weißgelb, solange die Wolke jung ist
uniform float hot = 0.0;
// wie schnell sich die Wolke mit dem Alter auflöst
uniform float erode = 0.75;

varying float v_age;
varying float v_seed;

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
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return v;
}

void vertex() {
	mat4 w = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	float a = INSTANCE_CUSTOM.x;
	w = w * mat4(vec4(cos(a), -sin(a), 0.0, 0.0), vec4(sin(a), cos(a), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * w;
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	v_age = INSTANCE_CUSTOM.y;
	v_seed = INSTANCE_CUSTOM.z * 37.0;
}

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float d = length(uv);
	vec2 o = vec2(v_seed, v_seed * 0.61);
	float n = fbm(uv * 1.7 + o + vec2(0.0, v_age * 0.9));
	float m = fbm(uv * 3.4 - o - vec2(v_age * 0.6, 0.0));
	// Umriss: ausgefranster Ball
	float shape = 1.0 - smoothstep(0.3, 1.0, d + (n - 0.5) * 0.95);
	float dens = shape * (0.55 + 0.75 * m);
	// Auflösen: mit dem Alter verschwinden erst die dünnen Stellen
	float thr = v_age * erode;
	float a = smoothstep(thr, thr + 0.22, dens);
	// Ballen: oben heller, unten dunkler, dazu feine Struktur
	float lit = 0.62 + 0.5 * m + 0.28 * (1.0 - UV.y) - 0.15 * d;
	vec3 c = COLOR.rgb * lit;
	float core = hot * smoothstep(0.45, 1.05, dens) * (1.0 - smoothstep(0.1, 0.55, v_age));
	c = mix(c, vec3(1.0, 0.96, 0.78), clamp(core, 0.0, 1.0));
	ALBEDO = c;
	ALPHA = clamp(COLOR.a * a, 0.0, 1.0);
}
