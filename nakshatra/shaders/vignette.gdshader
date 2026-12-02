shader_type canvas_item;

uniform float strength = 0.18;
uniform vec4 tint : source_color = vec4(0.030, 0.028, 0.024, 1.0);

void fragment() {
	vec2 uv = UV * 2.0 - 1.0;
	float edge = smoothstep(0.68, 1.52, length(uv));
	COLOR = vec4(tint.rgb, edge * strength);
}
