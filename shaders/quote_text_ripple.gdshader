shader_type canvas_item;


uniform float ripple_amount : hint_range(0.0, 0.05) = 0.0;
uniform float ripple_frequency : hint_range(1.0, 30.0) = 10.0;
uniform float ripple_speed : hint_range(0.0, 10.0) = 1.5;


void fragment() {
	vec2 uv = UV;

	float wave =
		sin(
			uv.y * ripple_frequency
			+ TIME * ripple_speed
		);

	uv.x += wave * ripple_amount;

	COLOR = texture(TEXTURE, uv) * COLOR;
}