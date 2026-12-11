shader_type spatial;
render_mode cull_disabled;

uniform vec3 colour: source_color;
uniform vec3 colour2: source_color;
uniform float alpha = 1.0;
uniform sampler2D noise;
uniform float noiseScale = 20.0;

varying vec3 worldPos;

void vertex() {
	worldPos = (MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 noiseLevel = texture(noise, worldPos.xz / noiseScale).rgb;
	ALBEDO = mix(colour, colour2, UV.y) * mix(colour, colour2, noiseLevel.r);
	ALPHA = alpha;
	if (!FRONT_FACING){
		NORMAL = -NORMAL;
	}
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
