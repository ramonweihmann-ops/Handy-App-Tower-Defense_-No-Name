shader_type spatial;
// Wie agent_bild.gdshader, aber als Licht aufaddiert: Blitzlicht an der Uhr und Brennfleck des Lasers von Mister Smoking.
// Größe, Drehung, Deckkraft und Farbe sind Instanzwerte, damit alle Lichter dasselbe Material teilen.
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, skip_vertex_transform, blend_add;

uniform sampler2D tex : source_color, filter_linear, repeat_disable;

instance uniform float size = 1.0;      // Kantenlänge (Weltmaß)
instance uniform float angle = 0.0;     // Drehung in der Bildebene
instance uniform float alpha = 1.0;
instance uniform vec4 tint : source_color = vec4(1.0);

void vertex() {
	vec2 q = VERTEX.xy * size;
	float c = cos(angle);
	float s = sin(angle);
	q = vec2(q.x * c - q.y * s, q.x * s + q.y * c);
	vec3 center = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	VERTEX = center + vec3(q, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
}

void fragment() {
	vec4 c = texture(tex, UV);
	ALBEDO = c.rgb * tint.rgb;
	ALPHA = c.a * alpha * tint.a;
}
