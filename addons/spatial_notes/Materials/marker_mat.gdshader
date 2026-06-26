shader_type spatial;

render_mode unshaded;

instance uniform vec4 color_status : source_color = vec4(1.0, 0.0, 0.0, 1.0);
instance uniform vec4 color_category : source_color = vec4(0.0, 1.0, 0.0, 1.0);

void vertex() {
	vec3 world_pos = MODEL_MATRIX[3].xyz;
    vec3 to_cam = normalize(INV_VIEW_MATRIX[3].xyz - world_pos);
    to_cam.y = 0.0;
    to_cam = normalize(to_cam);

    vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), to_cam));
    vec3 up = vec3(0.0, 1.0, 0.0);

    MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
        vec4(right, 0.0),
        vec4(up, 0.0),
        vec4(to_cam, 0.0),
        MODEL_MATRIX[3]
    );
}

void fragment() {
	const float split = 0.4;

    if (UV.y > split) {
        float t = (UV.y - split) / (1.0 - split);
        float half_width = 0.5 * (1.0 - t);
        if (abs(UV.x - 0.5) > half_width) {
            discard;
        }
    }
	if (UV.x < 0.1 || UV.x > 0.9) {
		discard;
	}
	
	if (UV.y < 0.20) {
		ALBEDO = color_status.rgb;
	} else {
		ALBEDO = color_category.rgb;
	}
	
}
