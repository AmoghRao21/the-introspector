shader_type canvas_item;

// We can control the strength of the effect from our script.
uniform float aberration_amount : hint_range(0.0, 0.1) = 0.0;

void fragment() {
	// Sample the red, green, and blue channels of the image at slightly different positions.
    vec2 red_offset = vec2(aberration_amount, 0.0);
    vec2 blue_offset = vec2(-aberration_amount, 0.0);

    float red = texture(TEXTURE, UV + red_offset).r;
    float green = texture(TEXTURE, UV).g;
    float blue = texture(TEXTURE, UV + blue_offset).b;

	// Combine the offset channels to create the final glitched color.
    COLOR = vec4(red, green, blue, texture(TEXTURE, UV).a);
}
