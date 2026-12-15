shader_type canvas_item;
float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898,78.233))) * 43758.5453);
}
void fragment() {
	vec2 p = floor(UV * vec2(640.,360.));
	vec3 sky = mix(vec3(.059,.073,.173), vec3(.34,.157,.269), smoothstep(.05,.69, UV.y));
	if(hash(p) > .99945 && UV.y < .54) {
		sky += vec3(.38,.39,.4) * (.75+.25*sin(TIME*1.4+p.x));
	}
	vec2 m = p - vec2(510.,60.);
	float d = length(m);
	sky += vec3(.24,.213,.112) * exp(-d*d/3200.);
	if (d < 24.) {
		float crater = hash(floor(m/3.))*.045 + hash(floor(m/7.))*.06;
		sky = vec3(1.,.937,.712) - crater - .065*step(20.,d);
	}
	COLOR = vec4(sky,1.);
}
