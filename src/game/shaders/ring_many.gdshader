// The rings of shots and pops over everything, all in one draw call (FxCards).
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never, depth_test_disabled;

#define MANY
#include "ring.gdshaderinc"
