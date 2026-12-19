shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

// Textured Duat underwater riverbed shader:
// Rippled river silt/sand, submerged stone slabs & pebbles, and animated
// underwater caustic light webs synchronized with the scrolling river current.

uniform float scroll_speed : hint_range(0.0, 16.0) = 4.8;
uniform float caustic_strength : hint_range(0.0, 3.0) = 1.35;
uniform vec3 silt_dark : source_color = vec3(0.04, 0.09, 0.10);
uniform vec3 sand_mid : source_color = vec3(0.11, 0.18, 0.16);
uniform vec3 stone_col : source_color = vec3(0.14, 0.16, 0.14);
uniform vec3 caustic_col : source_color = vec3(0.18, 0.88, 0.78);

varying vec3 v_world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 r = mat2(vec2(0.8, -0.6), vec2(0.6, 0.8));
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = r * p * 2.04 + vec2(13.7, 29.1);
		a *= 0.5;
	}
	return v;
}

float caustic_web(vec2 uv, float t) {
	vec2 p1 = uv * 0.55 + vec2(t * 0.18, -t * 0.24);
	vec2 p2 = uv * 0.72 + vec2(-t * 0.21, t * 0.16);
	float n1 = abs(fbm(p1) * 2.0 - 1.0);
	float n2 = abs(fbm(p2 + vec2(3.1, 7.4)) * 2.0 - 1.0);
	float ridge1 = pow(clamp(1.0 - n1 * 2.4, 0.0, 1.0), 3.0);
	float ridge2 = pow(clamp(1.0 - n2 * 2.4, 0.0, 1.0), 3.0);
	return clamp((ridge1 + ridge2) * 0.85, 0.0, 1.0);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Gentle sculpted sandbars & riverbed undulations.
	float dune = sin(wp.x * 0.14) * cos(wp.z * 0.11) * 0.65 + sin(wp.x * 0.35 + wp.z * 0.22) * 0.22;
	VERTEX.y += dune;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float flow_z = v_world_pos.z - TIME * scroll_speed;
	vec2 bed_uv = vec2(v_world_pos.x, flow_z);

	// Sand ripples + fine riverbed grit + patchy submerged stone slabs.
	float ripple = 0.5 + 0.5 * sin(bed_uv.y * 2.4 + fbm(bed_uv * 0.35) * 4.5);
	float grit = fbm(bed_uv * 1.85);
	float pebbles = smoothstep(0.62, 0.82, fbm(bed_uv * 3.4));

	// Approximate normal bump from ripples & pebbles.
	float eps = 0.15;
	float hx = fbm((bed_uv + vec2(eps, 0.0)) * 1.85);
	float hz = fbm((bed_uv + vec2(0.0, eps)) * 1.85);
	vec3 base_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 bump_n = normalize(base_n + vec3((grit - hx) * 2.6, 0.0, (grit - hz) * 2.6));
	NORMAL = normalize((VIEW_MATRIX * vec4(bump_n, 0.0)).xyz);

	vec3 col = mix(silt_dark, sand_mid, ripple * 0.65 + grit * 0.35);
	col = mix(col, stone_col, pebbles * 0.55);

	// Shimmering underwater caustic network projected from the rippling Duat surface.
	float caustics = caustic_web(bed_uv, TIME);
	float dist_fade = clamp(1.0 - smoothstep(22.0, 95.0, length(v_world_pos.xz)), 0.1, 1.0);

	ALBEDO = col + caustic_col * caustics * 0.35 * dist_fade;
	ROUGHNESS = mix(0.92, 0.58, pebbles);
	METALLIC = 0.05;
	EMISSION = caustic_col * caustics * caustic_strength * 0.42 * dist_fade;
}
