shader_type canvas_item;

uniform vec3 color_grid : source_color = vec3(0.0, 0.8, 1.0); // Cyan
uniform vec3 color_bg : source_color = vec3(0.05, 0.05, 0.1);   // Dark Blue/Black
uniform float speed = 0.2;

void fragment() {
	vec2 uv = UV;
	
	// --- SKY vs GROUND ---
	float horizon = 0.4;
	
	if (uv.y < horizon) {
		// SKY
		// Simple gradient
		float sky_grad = uv.y / horizon;
		vec3 sky_color = mix(vec3(0.1, 0.0, 0.3), color_bg, sky_grad);
		COLOR = vec4(sky_color, 1.0);
	} else {
		// GROUND (Grid)
		// Remap UV to ground plane
		float dist = (uv.y - horizon) / (1.0 - horizon); // 0 at horizon, 1 at bottom
		
		// 3D Perspective Projection
		// Z is depth. At bottom (dist=1), Z is small. At horizon (dist=0), Z is infinite.
		float z = 0.5 / max(dist, 0.001);
		
		// X Coordinate adjusted by depth
		float x = (uv.x - 0.5) * z;
		
		// Movement
		float z_move = z + TIME * speed;
		
		// Grid Generation
		float grid_size = 1.0;
		
		// Vertical Lines (constant X)
		float v_line = smoothstep(0.95, 1.0, abs(sin(x * 10.0)));
		
		// Horizontal Lines (moving Z)
		float h_line = smoothstep(0.95, 1.0, abs(sin(z_move * 10.0)));
		
		// Combine lines
		float grid = max(v_line, h_line);
		
		// Distance Fade (Fog)
		grid *= smoothstep(0.0, 0.5, dist); // Fade out near horizon
		
		vec3 ground_color = mix(color_bg, color_grid, grid);
		COLOR = vec4(ground_color, 1.0);
	}
}
