shader_type canvas_item;

uniform float dash_count : hint_range(1.0, 50.0) = 10.0;
uniform float dash_ratio : hint_range(0.1, 0.9) = 0.5; // Ratio of dash vs empty gap
uniform float speed : hint_range(-10.0, 10.0) = 2.0;
uniform vec4 line_color : source_color = vec4(0.7, 0.7, 0.7, 1.0);

void fragment() {
    // UV.x runs from 0.0 at start to 1.0 at end of Line2D
    float progress = (UV.x * dash_count) - (TIME * speed);
    
    // Get current position inside the repeating cycle (0.0 to 1.0)
    float pattern = fract(progress);
    
    // Fill color for dash portion, make transparent for gap portion
    if (pattern < dash_ratio) {
        COLOR = line_color;
    } else {
        COLOR = vec4(0.0);
    }
}
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
