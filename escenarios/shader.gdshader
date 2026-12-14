shader_type canvas_item;

uniform vec4 color_silueta : source_color = vec4(0.0, 1.0, 0.2, 0.2);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	// Pinta todos los píxeles visibles del color elegido y multiplica su transparencia original
	COLOR = vec4(color_silueta.rgb, tex.a * color_silueta.a);
}
