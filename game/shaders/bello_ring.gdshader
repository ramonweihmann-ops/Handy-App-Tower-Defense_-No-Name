shader_type spatial;
// Schallringe von Bello (battle/bark_fx.gd): beleuchteter, leicht selbst leuchtender Ring mit 3D-Wirkung.
// Farbe und Deckkraft sind Instanzwerte, damit alle Ringe dasselbe Material teilen.
render_mode blend_mix, depth_draw_never, cull_back, specular_disabled;

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float alpha = 1.0;
uniform float glow = 0.6;

void fragment() {
	ALBEDO = tint.rgb;
	EMISSION = tint.rgb * glow;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
