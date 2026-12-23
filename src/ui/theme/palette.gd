class_name Palette
extends RefCounted
## Colors used by code (theme builder, custom drawing). Change the look of a game here,
## then run tools/build_theme.cmd to regenerate the theme resource.

const BACKGROUND_DEEP: Color = Color("0a0c11")
const BACKGROUND: Color = Color("12151b")
const SURFACE: Color = Color("14171e")
const SURFACE_RAISED: Color = Color("1b1f28")
const SURFACE_HOVER: Color = Color("272c37")
const OUTLINE: Color = Color("343a46")
const OUTLINE_BRIGHT: Color = Color("8c7a58")
const TEXT: Color = Color("e2ddd0")
const TEXT_DIM: Color = Color("8b909b")
const ACCENT: Color = Color("d8a65c")
const ACCENT_BRIGHT: Color = Color("b98440")
const ACCENT_TEXT: Color = Color("f6e6c4")
const FOCUS: Color = Color("e7c485")
const COIN: Color = Color("d6b06a")
const STAR: Color = Color("d6b06a")
## Words on dark ground.
const LIGHT: Color = Color("e2ddd0")

## Set by Settings. When on, meaning is never carried by red against green.
static var color_safe: bool = false


static func positive() -> Color:
	return Color("7fb0e0") if color_safe else Color("8fb58a")


static func negative() -> Color:
	return Color("e0962f") if color_safe else Color("d0705a")


static func pickup() -> Color:
	return Color("7fb0e0") if color_safe else Color("7fb0b0")
