shader_type spatial;
// Portal der Monster (MonsterFx.portal): Scheibe zur Kamera, die sich öffnet, mit drei Spiralarmen dreht, einen hellen,
// flackernden Rand hat und sich wieder schließt. progress 0–1 über die ganze Dauer.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

instance uniform vec4 tint : source_color = vec4(0.6, 0.3, 1.0, 1.0);
instance uniform float progress = 0.0;

void vertex() {
	mat4 w = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = VIEW_MATRIX * w;
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	uv.y *= 0.8;   // etwas höher als breit
	float r = length(uv);
	float ang = atan(uv.y, uv.x);
	float open = smoothstep(0.0, 0.22, progress) * (1.0 - smoothstep(0.68, 1.0, progress));
	float R = 0.92 * open;
	// Spiralarme drehen sich nach innen, schneller zur Mitte hin
	float spiral = sin(ang * 3.0 + r * 13.0 - TIME * 10.0 - progress * 8.0) * 0.5 + 0.5;
	float wisps = sin(ang * 7.0 - r * 20.0 + TIME * 6.0) * 0.5 + 0.5;
	float inside = smoothstep(R + 0.02, R - 0.08, r);
	float depth = smoothstep(0.0, max(R, 0.001), r);
	float rim = smoothstep(0.1, 0.0, abs(r - R)) * (0.75 + 0.25 * sin(ang * 11.0 + TIME * 18.0));
	float halo = smoothstep(0.32, 0.0, r - R) * step(R, r) * open;
	vec3 deep = vec3(0.03, 0.0, 0.07);   // dunkler Schlund, damit sich das Portal vom Boden abhebt
	vec3 col = mix(deep, tint.rgb * 1.4, spiral * depth * 0.9);
	col += tint.rgb * wisps * depth * 0.35;
	col = mix(col, mix(tint.rgb, vec3(1.0), 0.55), rim);
	col = mix(col, tint.rgb, halo * (1.0 - inside));
	float a = inside * (0.82 + 0.18 * spiral * depth) + rim + halo * 0.45;
	ALBEDO = min(col, vec3(1.0));
	ALPHA = clamp(a * open, 0.0, 1.0);
}
