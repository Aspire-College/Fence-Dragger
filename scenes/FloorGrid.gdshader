shader_type spatial;
// No unshaded - we want light interaction for the polished look
// but we'll keep it very controlled

uniform vec3 base_color : source_color = vec3(0.01, 0.01, 0.02);
uniform float roughness : hint_range(0.0, 1.0) = 0.1; // Very smooth
uniform float metallic : hint_range(0.0, 1.0) = 0.5;

void fragment() {
	// Simple, clean gradient from center to edges to give depth
	float dist = distance(UV, vec2(0.5));
	vec3 color = mix(base_color, base_color * 0.5, dist);
	
	ALBEDO = color;
	ROUGHNESS = roughness;
	METALLIC = metallic;
	SPECULAR = 0.5;
}
