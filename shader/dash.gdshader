shader_type canvas_item;

uniform float blueness : hint_range(0.0, 1.0, 0.05);
uniform float red_green : hint_range(0.0, 1.0, 0.05);
uniform float darkening : hint_range(0.0, 1.0, 0.05);
uniform float hit_opacity = 0;

void fragment() {
	vec4 sprite = texture(TEXTURE, UV);
	
	sprite.rgb = (vec3(red_green * sprite.rg,  blueness* sprite.b) - vec3(darkening));
	
	COLOR.rgb = texture(TEXTURE, UV).rgb * (1.0 - hit_opacity) + sprite.rgb * hit_opacity;
	
	//COLOR.r = redness;
	
	// Place fragment code here.
}
