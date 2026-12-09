shader_type spatial;
// Kreis am Boden unter Bellos Druckwelle (battle/bark_fx.gd, Bilder aus tools/fx/bello_ringe.py), flach auf der Brücke.
// Die Deckkraft ist ein Instanzwert, damit alle Kreise einer Art dasselbe Material teilen.
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

uniform sampler2D tex : source_color, filter_linear, repeat_disable;
instance uniform float alpha = 1.0;

void fragment() {
	vec4 c = texture(tex, UV);
	ALBEDO = c.rgb;
	ALPHA = c.a * clamp(alpha, 0.0, 1.0);
}
