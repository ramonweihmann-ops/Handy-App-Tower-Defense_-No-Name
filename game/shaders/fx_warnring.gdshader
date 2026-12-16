shader_type spatial;
// Warnring der Boss-Fähigkeiten (WarnRing): dunkle Kontur außen und innen, damit er auch auf hellem Eis und Schnee
// zu sehen ist, darin ein leuchtendes Band mit laufenden Streifen, nach innen ziehende Wellen und eine Füllung,
// die mit progress bis zum Rand wächst. Kurz vor dem Einschlag blinkt alles schneller.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

instance uniform vec4 tint : source_color = vec4(1.0, 0.25, 0.2, 1.0);
instance uniform float progress = 0.0;

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float d = length(uv);
	if (d > 1.0) {
		discard;
	}
	float ang = atan(uv.y, uv.x);
	float p = clamp(progress, 0.0, 1.0);
	float speed = mix(4.0, 14.0, p * p);
	float blink = 0.75 + 0.25 * sin(TIME * speed);
	// Kontur und Band
	float outer = smoothstep(1.0, 0.97, d) * smoothstep(0.76, 0.8, d);
	float band = smoothstep(0.965, 0.94, d) * smoothstep(0.8, 0.83, d);
	float dash = step(0.5, fract(ang / 6.2832 * 18.0 + TIME * 0.6));
	float inner_line = smoothstep(0.025, 0.0, abs(d - 0.79));
	// Füllung wächst bis zum Rand, die Front leuchtet
	float fill = smoothstep(p + 0.01, p - 0.01, d / 0.8);
	float front = smoothstep(0.06, 0.0, abs(d / 0.8 - p)) * step(d, 0.8);
	// Wellen ziehen nach innen
	float waves = smoothstep(0.1, 0.0, abs(fract(d * 2.5 + TIME * 1.6) - 0.5) - 0.38) * step(d, 0.78);
	vec3 bright = mix(tint.rgb, vec3(1.0), 0.35);
	vec3 col = vec3(0.04, 0.05, 0.08);
	float a = outer * 0.75;
	col = mix(col, bright, band * (0.75 + 0.25 * dash));
	a = max(a, band);
	col = mix(col, tint.rgb, fill * (1.0 - band));
	a = max(a, fill * (0.38 + 0.27 * p) * blink);
	col = mix(col, bright, front);
	a = max(a, front * 0.9);
	col = mix(col, bright, waves * 0.6 * (1.0 - fill));
	a = max(a, waves * 0.35 * (1.0 - fill));
	col = mix(col, vec3(0.04, 0.05, 0.08), inner_line * 0.8);
	a = max(a, inner_line * 0.5);
	ALBEDO = col;
	ALPHA = clamp(a * tint.a, 0.0, 1.0);
}
