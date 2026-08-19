shader_type canvas_item;

uniform vec4 dark_sand : source_color = vec4(0.16, 0.09, 0.04, 1.0);
uniform vec4 light_sand : source_color = vec4(0.53, 0.37, 0.18, 1.0);
uniform float grain_scale : hint_range(10.0, 300.0) = 150.0;
uniform float drift_speed : hint_range(0.0, 5.0) = 0.28;
uniform float swirl_strength : hint_range(0.0, 0.1) = 0.02;
uniform float density : hint_range(0.0, 1.0) = 0.55;
uniform float edge_fade : hint_range(0.0, 1.0) = 0.14;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);

	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));

	vec2 u = f * f * (3.0 - 2.0 * f);

	return mix(a, b, u.x) +
		(c - a) * u.y * (1.0 - u.x) +
		(d - b) * u.x * u.y;
}

void fragment() {
	vec2 uv = UV;
	float t = TIME * drift_speed;

	vec2 moved_uv = uv;
	moved_uv.x += t * 0.08;
	moved_uv.y += sin((uv.x + t) * 8.0) * swirl_strength;

	float base_noise = noise(moved_uv * grain_scale);
	float grain_noise = noise(moved_uv * (grain_scale * 0.35) + vec2(5.3, 2.7));
	float grains = mix(base_noise, grain_noise, 0.4);

	float dunes = 0.5 + 0.5 * sin(uv.y * 18.0 + uv.x * 8.0 - t * 3.0);
	float sand_pattern = mix(grains, dunes, 0.25);

	float particles = smoothstep(1.0 - density, 1.0, sand_pattern);
	float haze = smoothstep(0.20, 0.95, sand_pattern) * 0.55;

	float vignette_x = smoothstep(0.0, edge_fade, uv.x) * (1.0 - smoothstep(1.0 - edge_fade, 1.0, uv.x));
	float vignette_y = smoothstep(0.0, edge_fade, uv.y) * (1.0 - smoothstep(1.0 - edge_fade, 1.0, uv.y));
	float mask = vignette_x * vignette_y;

	vec3 color = mix(dark_sand.rgb, light_sand.rgb, sand_pattern);
	float alpha = (particles * 0.35 + haze * 0.30) * mask;

	COLOR = vec4(color, alpha);
}
