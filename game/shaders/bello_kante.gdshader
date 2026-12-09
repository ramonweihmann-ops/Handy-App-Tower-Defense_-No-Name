shader_type spatial;
// Dunkle Kante um Bellos Schallringe (battle/bark_fx.gd): ein etwas dickerer Ring, von dem nur die Rückseite gezeichnet
// wird. So bekommt der helle Ring davor eine Comic-Kontur. Farbe und Deckkraft sind Instanzwerte.
render_mode unshaded, blend_mix, depth_draw_never, cull_front;

instance uniform vec4 tint : source_color = vec4(1.0);
instance uniform float alpha = 1.0;

void fragment() {
	ALBEDO = tint.rgb;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
