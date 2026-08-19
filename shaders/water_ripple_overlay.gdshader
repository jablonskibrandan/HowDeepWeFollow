shader_type canvas_item;

uniform vec4 deep_color : source_color = vec4(0.03, 0.10, 0.18, 1.0);
uniform vec4 highlight_color : source_color = vec4(0.35, 0.56, 0.72, 1.0);
uniform float ripple_scale : hint_range(1.0, 40.0) = 12.0;
uniform float ripple_speed : hint_range(0.0, 5.0) = 0.55;
uniform float distortion : hint_range(0.0, 0.2) = 0.03;
uniform float ripple_intensity : hint_range(0.0, 2.0) = 0.75;
uniform float edge_fade : hint_range(0.0, 1.0) = 0.18;

void fragment() {
	vec2 uv = UV;
	float t = TIME * ripple_speed;

	float wave1 = sin((uv.y * ripple_scale + t) * 6.28318);
	float wave2 = sin((uv.x * ripple_scale * 0.75 - t * 1.2) * 6.28318);
	float wave3 = sin(((uv.x + uv.y) * ripple_scale * 0.5 + t * 0.75) * 6.28318);

	vec2 distorted_uv = uv;
	distorted_uv.x += (wave1 + wave3) * distortion;
	distorted_uv.y += wave2 * distortion * 0.8;

	float ripples = 0.0;
	ripples += 0.5 + 0.5 * sin((distorted_uv.x * 10.0 + distorted_uv.y * 16.0 + t * 3.2));
	ripples += 0.5 + 0.5 * sin((distorted_uv.x * 18.0 - distorted_uv.y * 11.0 - t * 2.4));
	ripples *= 0.5;

	float vignette_x = smoothstep(0.0, edge_fade, uv.x) * (1.0 - smoothstep(1.0 - edge_fade, 1.0, uv.x));
	float vignette_y = smoothstep(0.0, edge_fade, uv.y) * (1.0 - smoothstep(1.0 - edge_fade, 1.0, uv.y));
	float mask = vignette_x * vignette_y;

	vec3 color = mix(deep_color.rgb, highlight_color.rgb, ripples * ripple_intensity);
	float alpha = (0.25 + ripples * 0.45) * mask;

	COLOR = vec4(color, alpha);
}
