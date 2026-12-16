shader_type spatial;
// Leuchtende Teilchen der Monster-Effekte (MonsterFx): weicher Lichtfleck (Blitz, Glut) als Billboard oder,
// mit streak = true, ein gestreckter Funke, der mit particle_flag_align_y der Flugrichtung folgt.
// Farbe aus der Farbrampe der Teilchen (COLOR), Deckkraft aus der Helligkeit (normale Mischung: additiv wird im
// Kompatibilitäts-Renderer als Deckfarbe gezeichnet).
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform bool streak = false;
// Glut flackert (je Teilchen anders)
uniform float flicker = 0.0;
// Einzelnes Lichtteil ohne Teilchen (MonsterFx.ammo_hop): Farbe je Instanz
instance uniform vec4 tint : source_color = vec4(1.0);

varying float v_seed;

void vertex() {
	v_seed = INSTANCE_CUSTOM.z * 31.0;
	if (!streak) {
		mat4 w = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
		MODELVIEW_MATRIX = VIEW_MATRIX * w;
		MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	}
}

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float a;
	if (streak) {
		// schmaler Strich mit hellem Kopf (oben) und auslaufendem Schweif
		float across = 1.0 - abs(uv.x);
		float along = 1.0 - (uv.y * 0.5 + 0.5);
		a = pow(max(across, 0.0001), 2.5) * smoothstep(0.0, 0.85, along) * smoothstep(1.0, 0.85, along);
	} else {
		float d = length(uv);
		a = pow(max(1.0 - d, 0.0001), 2.2);
		a += pow(max(1.0 - d, 0.0001), 8.0) * 1.5;
	}
	float f = 1.0 - flicker * (0.5 + 0.5 * sin(TIME * 23.0 + v_seed * 6.0)) * 0.6;
	vec3 c = min(COLOR.rgb * tint.rgb + vec3(0.7) * a * a, vec3(1.0));
	ALBEDO = c;
	ALPHA = clamp(a * COLOR.a * f, 0.0, 1.0);
}
