// How calm the room is, 0 while building and 1 while a wave runs (RoomView.hush): bricks,
// toys and floor step back so that the bugs are the loudest thing on the screen.
global uniform float calm;

// Less color and a little darker. share says how much this surface steps back.
vec3 hushed(vec3 color, float share) {
	float k = calm * share;
	float grey = dot(color, vec3(0.3, 0.55, 0.15));
	return mix(color, vec3(grey), 0.5 * k) * (1.0 - 0.16 * k);
}

// The floor under the bugs fades to one quiet tone that the bugs of the room stand out from.
vec3 quiet_floor(vec3 color, vec3 tone) {
	return mix(color, tone, calm * 0.75);
}
