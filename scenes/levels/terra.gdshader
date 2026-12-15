shader_type canvas_item;
uniform float columns = 10.;
varying vec2 position_px;
void vertex() {
	position_px = VERTEX + vec2(9.0);
}
float noise_at(vec2 v) {
	return fract(sin(dot(v,vec2(51.23,12.87)))*4502.0);
}
void fragment() {
	vec2 p = floor(position_px);
	float x = p.x;
	float y = p.y;
	vec3 color = vec3(.025,.17,.164);
	if(y < 29.) color = vec3(.02,.292,.184);
	float line = 51. + floor(noise_at(vec2(floor(x/14.),0.))*4.)*3.;
	if(y >= line) {
		color = vec3(.157,.066,.105);
		if(y > 65.) {
			color = vec3(.207,.11,.112);
			float rnd = noise_at(floor(p/vec2(11.,7.)));
			if(mod(x,11.)<9. && mod(y,7.)<4. && rnd>.72)
				color += (rnd>.88 ? .057 : -.051) * vec3(1.,.67,.43);
		}
	} else if (mod(x+y*.55,72.) < 9.) color *= .80;
	if(y < 15. || x < 12. || x >= columns*18.-12.) {
		vec2 brick = y<15. ? vec2(x,y) : vec2(y-15.,min(x,columns*18.-1.-x));
		vec2 uv = mod(brick,vec2(18.,15.));
		float v = noise_at(floor(brick/vec2(18.,15.)));
		color = vec3(.115,.114,.176)+.035*v;
		if(uv.y>9.) color*=.77;
		if(uv.x<2.) color*=1.24;
		if(uv.y<2.) color=vec3(.34,.262,.236)+v*.09;
		if(uv.x>=17. || uv.y>=13. || (y>=15. && uv.y>=11.)) color=vec3(.042,.034,.085);
	}
	COLOR=vec4(color,1.);
}

