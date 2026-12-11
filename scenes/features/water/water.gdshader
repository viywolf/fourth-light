shader_type spatial;
render_mode specular_toon, cull_disabled;

uniform vec3 albedo: source_color;
uniform float metallic: hint_range(0.0, 1.0) = 0;
uniform float roughness: hint_range(0.0, 1.0) = 0.3;
uniform sampler2D texture_normal;
uniform sampler2D texture_normal2;
uniform sampler2D normal_map;

varying vec2 tex_position;

void vertex() {
	tex_position = VERTEX.xz / 2.0 + 0.5;
	float height = texture(normal_map, tex_position).x;
  	VERTEX.y += height * 0.2 - 0.1;
}

void fragment() {
	vec3 normal_blend = mix(texture(texture_normal, UV).rgb, texture(texture_normal2, UV).rgb, 0.5);
	
	RIM = 0.2;
	ALBEDO = albedo;
	METALLIC = metallic;
	ROUGHNESS = roughness;
	NORMAL_MAP = normal_blend;
	ALPHA = 0.8;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
