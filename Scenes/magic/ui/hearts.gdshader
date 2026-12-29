shader_type canvas_item;
// Vertex colour red = how colourful, green = how bright.
varying vec4 look;
void vertex() { look = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float grey = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(mix(vec3(grey), c.rgb, look.r) * look.g, c.a * look.a);
}
