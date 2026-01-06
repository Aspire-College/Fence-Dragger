shader_type spatial;
render_mode cull_disabled, unshaded, blend_add;

uniform vec3 color : source_color = vec3(0.4, 1.0, 0.7); // Soft Mint Green
uniform float speed : hint_range(0.1, 5.0) = 0.5;
uniform sampler2D noise_texture;

void fragment() {
	vec2 uv = UV;
	
	// Scroll noise
	float noise = texture(noise_texture, uv + vec2(TIME * speed * 0.1, 0.0)).r;
	
	// Create a soft foggy pulse
	// Instead of hard cracks, we use a wide smoothstep
	float energy = smoothstep(0.2, 0.8, noise);
	
	// Soft edges (top and bottom fade)
	float vertical_fade = 1.0 - pow(abs(uv.y - 0.5) * 2.0, 4.0);
	
	vec3 final_color = color;
	
	// Composition
	ALBEDO = final_color;
	// Alpha is determined by the soft energy pulse and vertical fade
	ALPHA = energy * vertical_fade * 0.8; 
	EMISSION = final_color * 1.5; // Moderate glow
}