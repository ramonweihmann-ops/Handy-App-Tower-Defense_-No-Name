shader_type canvas_item;
// Fläche einer Angebots-Karte (Mockup „Angebote und Aktionen“, freigegeben am 29.12.2026): Farbverlauf, langsam drehende
// Strahlen, umlaufender Goldrand mit Schimmer nach außen, wahlweise violetter Fuß und ein Lichtstreifen, der darüberläuft.
// Alle Maße in Mockup-Punkten; das Rechteck ist ringsum um „rand“ größer als die Karte (Platz für den Schimmer).
uniform vec2 karte = vec2(362.0, 248.0);
uniform float rand = 14.0;
uniform float radius = 20.0;
uniform float dicke = 3.5;
uniform vec4 oben : source_color = vec4(0.94, 0.36, 0.53, 1.0);
uniform vec4 unten : source_color = vec4(0.69, 0.15, 0.37, 1.0);
uniform bool quer = false;             // Verlauf von links nach rechts (Prime-Karte)
uniform vec2 mitte = vec2(181.0, 75.0); // Mittelpunkt der Strahlen
uniform float innen = 35.0;            // Strahlen blenden von hier …
uniform float aussen = 272.0;          // … bis hier aus
uniform float feld = 24.0;             // Winkel eines Strahls mit Lücke, davon leuchtet „strahl“
uniform float strahl = 9.0;
uniform float kraft = 0.19;
uniform float fuss = 0.0;              // Höhe des violetten Fußes (0 = keiner)
uniform float streifen = 0.0;          // 1 = Lichtstreifen über die ganze Karte
uniform float versatz = 0.0;           // damit nicht alle Karten im Gleichschritt glänzen

float kante(vec2 p, vec2 halb, float r) {
	vec2 q = abs(p) - halb + r;
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec3 gold(float a) {
	// Farben des umlaufenden Randes (Stellen wie im Mockup)
	const vec3 g1 = vec3(1.0, 0.71, 0.18);
	const vec3 hell = vec3(1.0, 0.973, 0.847);
	const vec3 g2 = vec3(1.0, 0.827, 0.302);
	const vec3 g3 = vec3(0.91, 0.541, 0.071);
	vec3 c = mix(g1, hell, smoothstep(0.0, 0.09, a));
	c = mix(c, g2, smoothstep(0.09, 0.18, a));
	c = mix(c, g3, smoothstep(0.18, 0.34, a));
	c = mix(c, g2, smoothstep(0.34, 0.48, a));
	c = mix(c, hell, smoothstep(0.48, 0.57, a));
	c = mix(c, g2, smoothstep(0.57, 0.66, a));
	c = mix(c, g3, smoothstep(0.66, 0.84, a));
	return mix(c, g1, smoothstep(0.84, 1.0, a));
}

void fragment() {
	vec2 p = UV * (karte + 2.0 * rand) - rand;
	vec2 m = p - karte * 0.5;
	float d = kante(m, karte * 0.5, radius);
	float w = max(fwidth(d), 0.001);
	float t = TIME + versatz;
	// Fläche
	float f = quer ? clamp(p.x / karte.x + (p.y / karte.y - 0.5) * 0.12, 0.0, 1.0) : p.y / karte.y;
	vec3 c = mix(oben.rgb, unten.rgb, f);
	vec2 sp = p - mitte;
	float wi = mod(degrees(atan(sp.y, sp.x)) + t * (feld > 26.0 ? 22.5 : 10.6), feld);
	float weich = max(0.4, 60.0 / max(length(sp), 1.0) * w);
	float an = smoothstep(0.0, weich, wi) * (1.0 - smoothstep(strahl, strahl + weich, wi));
	c = mix(c, vec3(1.0), an * kraft * (1.0 - smoothstep(innen, aussen, length(sp))));
	c = mix(c, vec3(1.0), 0.32 * smoothstep(-9.0, 0.0, d + dicke));
	if (fuss > 0.0) {
		float y = p.y - (karte.y - dicke - fuss);
		vec3 v = mix(vec3(0.486, 0.286, 0.969), vec3(0.329, 0.137, 0.816), clamp(y / fuss, 0.0, 1.0));
		v = mix(vec3(0.718, 0.612, 0.961), v, smoothstep(2.0 - w, 2.0 + w, y));
		c = mix(c, v, smoothstep(-w, w, y));
	}
	if (streifen > 0.0) {
		float ph = fract(t / 3.8);
		float x = mix(-0.6, 1.5, smoothstep(0.45, 0.85, ph)) * karte.x;
		float s = abs(p.x + (p.y - karte.y * 0.5) * 0.32 - x);
		c = mix(c, vec3(1.0), 0.6 * streifen * (1.0 - smoothstep(0.0, karte.x * 0.17, s)));
	}
	// Goldrand
	float a = fract((atan(m.y / karte.y, m.x / karte.x) / 6.2831853) - t / 3.6);
	c = mix(c, gold(a), smoothstep(-dicke - w * 0.7, -dicke + w * 0.7, d));
	// Schimmer nach außen
	float nah = clamp(1.0 - d / rand, 0.0, 1.0);
	float puls = mix(0.25, 0.7, 0.5 + 0.5 * cos(t * 2.618));
	float voll = 1.0 - smoothstep(-w * 0.7, w * 0.7, d);
	COLOR = vec4(mix(vec3(1.0, 0.831, 0.353), c, voll), max(voll, nah * nah * puls * 0.75));
}
