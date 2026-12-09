shader_type spatial;
// Aufaddiertes Licht in Bellos Bellen (battle/bark_fx.gd): der Schallkegel zwischen Maul und Ziel (cone = 1, zum Ziel hin
// heller, mit feinen Längsstreifen) und die Kuppel der Druckwelle (cone = 0). Farbe und Deckkraft sind Instanzwerte.
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float alpha = 1.0;
instance uniform float cone = 0.0;

void fragment() {
	float a = 1.0;
	if (cone > 0.5) {
		// UV.y: 0 am weiten Ende (zum Ziel), 1 am Maul
		float g = mix(0.5, 0.22, smoothstep(0.0, 0.55, UV.y)) * (1.0 - smoothstep(0.55, 1.0, UV.y));
		float stripe = step(fract(UV.x * 8.0), 0.25) * 0.28;
		a = clamp(g + stripe * (1.0 - UV.y), 0.0, 1.0);
	}
	ALBEDO = tint.rgb;
	ALPHA = clamp(a * alpha, 0.0, 1.0);
}
