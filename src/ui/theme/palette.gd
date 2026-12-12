class_name Palette
extends RefCounted
## Colors used by code (theme builder, custom drawing). Change the look of a game here,
## then run tools/build_theme.cmd to regenerate the theme resource.

const BACKGROUND_DEEP: Color = Color("2a2238")
const BACKGROUND: Color = Color("f3e6cc")
const BACKGROUND_GLOW: Color = Color("ffd98a")
const SURFACE: Color = Color("fff8ea")
const SURFACE_RAISED: Color = Color("ffe3a6")
const SURFACE_HOVER: Color = Color("ffd27a")
const OUTLINE: Color = Color("d9b877")
const OUTLINE_BRIGHT: Color = Color("b98a3e")
const TEXT: Color = Color("2d2545")
const TEXT_DIM: Color = Color("675f7d")
const ACCENT: Color = Color("c81d25")
const ACCENT_BRIGHT: Color = Color("e5383b")
const ACCENT_TEXT: Color = Color("ffffff")
const FOCUS: Color = Color("1d6fe0")
const COIN: Color = Color("b06a00")
const STAR: Color = Color("f2a900")

## Set by Settings. When on, meaning is never carried by red against green.
static var color_safe: bool = false


static func positive() -> Color:
	return Color("1d6fe0") if color_safe else Color("1f8f4d")


static func negative() -> Color:
	return Color("c25e00") if color_safe else Color("c81d25")


static func pickup() -> Color:
	return Color("1d6fe0") if color_safe else Color("138a8a")
