class_name ThemeBuilder
extends RefCounted
## Builds the UI theme in code. tools/build_theme.gd saves the result to main_theme.tres,
## which the project uses as its default theme. Edit here, rebuild, commit both.

const FONT_PATH: String = "res://assets/fonts/Overpass-Variable.ttf"
const FONT_SIZE: int = 30
const FONT_SIZE_SMALL: int = 26
const FONT_SIZE_BUTTON: int = 32
const FONT_SIZE_HEADER: int = 50
const FONT_SIZE_TITLE: int = 96
const RADIUS: int = 2
## How narrow the letters of the small labels in the tray are.
const SLIM: float = 0.82
## The button a page is about: dark wood with an edge of brass.
const PRIMARY: Color = Color("2b2114")
const PRIMARY_EDGE: Color = Color("c99a55")
## Slates behind the numbers and words on the tray.
const SLATE: Color = Color("0c0f14")
## Boards of the tray, see TrayBody. Named here: this file must not need any scene code.
const TRAY_FRAME: float = 20.0


static func build() -> Theme:
	var theme: Theme = Theme.new()
	var regular: Font = font(350)
	var medium: Font = font(480)
	var bold: Font = font(620)
	theme.default_font = regular
	theme.default_font_size = FONT_SIZE
	_labels(theme, medium, bold)
	_buttons(theme, medium)
	_panels(theme)
	_sliders(theme)
	_switches(theme)
	_scrolling(theme)
	return theme


static func font(weight: int) -> FontVariation:
	var letters: FontVariation = FontVariation.new()
	var base: Font = load(FONT_PATH)
	letters.base_font = base
	var tag: int = TextServerManager.get_primary_interface().name_to_tag("wght")
	letters.variation_opentype = {tag: weight}
	return letters


## Narrow letters for the labels under the toys.
static func slim() -> FontVariation:
	var letters: FontVariation = font(520)
	letters.variation_transform = Transform2D(Vector2(SLIM, 0.0), Vector2(0.0, 1.0), Vector2.ZERO)
	# The transform makes the letters narrower, not the way from one to the next.
	letters.spacing_glyph = -2
	return letters


static func _labels(theme: Theme, medium: Font, bold: Font) -> void:
	theme.set_color("font_color", "Label", Palette.TEXT)
	_label_variation(theme, "TitleLabel", bold, FONT_SIZE_TITLE, Palette.TEXT)
	_label_variation(theme, "HeaderLabel", bold, FONT_SIZE_HEADER, Palette.TEXT)
	_label_variation(theme, "SectionLabel", medium, FONT_SIZE_SMALL, Palette.ACCENT)
	_label_variation(theme, "DimLabel", theme.default_font, FONT_SIZE_SMALL, Palette.TEXT_DIM)
	_label_variation(theme, "AccentLabel", medium, 34, Palette.ACCENT)
	_label_variation(theme, "KeycapLabel", medium, 24, Palette.TEXT)
	_label_variation(theme, "ScoreLabel", bold, 72, Palette.TEXT)
	_label_variation(theme, "StatLabel", bold, 40, Palette.TEXT)
	_label_variation(theme, "SmallBoldLabel", bold, 26, Palette.TEXT)
	_label_variation(theme, "LightLabel", medium, 28, Palette.LIGHT)
	var title: FontVariation = font(300)
	title.spacing_glyph = 14
	theme.set_font("font", "TitleLabel", title)
	theme.set_color("font_color", "TitleLabel", Color("ece6d8"))
	theme.set_color("font_shadow_color", "TitleLabel", Color(0.0, 0.0, 0.0, 0.6))
	theme.set_constant("shadow_offset_y", "TitleLabel", 3)
	theme.set_constant("shadow_outline_size", "TitleLabel", 8)


static func _label_variation(
	theme: Theme, type: String, font: Font, size: int, color: Color
) -> void:
	theme.set_type_variation(type, "Label")
	theme.set_font("font", type, font)
	theme.set_font_size("font_size", type, size)
	theme.set_color("font_color", type, color)


static func _buttons(theme: Theme, font: Font) -> void:
	theme.set_font("font", "Button", font)
	theme.set_font_size("font_size", "Button", FONT_SIZE_BUTTON)
	theme.set_color("font_color", "Button", Palette.TEXT)
	theme.set_color("font_hover_color", "Button", Palette.TEXT)
	theme.set_color("font_focus_color", "Button", Palette.TEXT)
	theme.set_color("font_pressed_color", "Button", Palette.ACCENT_TEXT)
	theme.set_color("font_hover_pressed_color", "Button", Palette.ACCENT_TEXT)
	theme.set_color("font_disabled_color", "Button", Color(Palette.TEXT_DIM, 0.6))
	theme.set_stylebox("normal", "Button", _box(Palette.SURFACE_RAISED, Palette.OUTLINE, 1))
	theme.set_stylebox("hover", "Button", _box(Palette.SURFACE_HOVER, Palette.OUTLINE_BRIGHT, 1))
	theme.set_stylebox("pressed", "Button", _box(Color("3a2f1d"), PRIMARY_EDGE, 1))
	theme.set_stylebox("disabled", "Button", _box(Palette.SURFACE, Palette.SURFACE_RAISED, 1))
	theme.set_stylebox("focus", "Button", _focus_ring(Palette.FOCUS))

	theme.set_type_variation("PrimaryButton", "Button")
	theme.set_color("font_color", "PrimaryButton", Palette.ACCENT_TEXT)
	theme.set_color("font_hover_color", "PrimaryButton", Palette.ACCENT_TEXT)
	theme.set_color("font_focus_color", "PrimaryButton", Palette.ACCENT_TEXT)
	theme.set_color("font_pressed_color", "PrimaryButton", Palette.ACCENT_TEXT)
	theme.set_stylebox("normal", "PrimaryButton", _box(PRIMARY, PRIMARY_EDGE, 1))
	theme.set_stylebox("hover", "PrimaryButton", _box(PRIMARY.lightened(0.09), Palette.FOCUS, 1))
	theme.set_stylebox("pressed", "PrimaryButton", _box(PRIMARY.lightened(0.16), PRIMARY_EDGE, 1))
	theme.set_stylebox("focus", "PrimaryButton", _focus_ring(Palette.FOCUS))

	# The bricks on offer lie in open drawers.
	theme.set_type_variation("DrawerButton", "Button")
	theme.set_stylebox("normal", "DrawerButton", _box(Color("171b22"), Palette.OUTLINE, 1))
	theme.set_stylebox("hover", "DrawerButton", _box(Color("1f242e"), Palette.OUTLINE_BRIGHT, 1))
	theme.set_stylebox("pressed", "DrawerButton", _box(Color("26241f"), PRIMARY_EDGE, 1))
	theme.set_color("font_pressed_color", "DrawerButton", Palette.TEXT)
	theme.set_color("font_hover_pressed_color", "DrawerButton", Palette.TEXT)
	# A niche of the shop draws itself (ToyButton).
	theme.set_type_variation("NicheButton", "Button")
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		theme.set_stylebox(state, "NicheButton", StyleBoxEmpty.new())

	theme.set_type_variation("SmallButton", "Button")
	theme.set_font_size("font_size", "SmallButton", FONT_SIZE_SMALL)
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		var small: StyleBoxFlat = theme.get_stylebox(state, "Button").duplicate()
		small.content_margin_left = 20.0
		small.content_margin_right = 20.0
		small.content_margin_top = 8.0
		small.content_margin_bottom = 8.0
		theme.set_stylebox(state, "SmallButton", small)
	var small_focus: StyleBoxFlat = _focus_ring(Palette.FOCUS)
	theme.set_stylebox("focus", "SmallButton", small_focus)


static func _panels(theme: Theme) -> void:
	var panel: StyleBoxFlat = _box(Palette.SURFACE, Palette.OUTLINE, 1)
	panel.set_content_margin_all(48.0)
	panel.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	panel.shadow_size = 24
	panel.shadow_offset = Vector2(0.0, 12.0)
	theme.set_stylebox("panel", "PanelContainer", panel)

	var row: StyleBoxFlat = _box(Color(Palette.SURFACE_RAISED, 0.6), Color.TRANSPARENT, 0)
	row.content_margin_left = 28.0
	row.content_margin_right = 20.0
	row.content_margin_top = 10.0
	row.content_margin_bottom = 10.0
	var hud: StyleBoxFlat = _box(Palette.SURFACE, Palette.OUTLINE, 1)
	hud.set_content_margin_all(14.0)
	hud.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	hud.shadow_size = 10
	hud.shadow_offset = Vector2(0.0, 4.0)
	theme.set_type_variation("HudPanel", "PanelContainer")
	theme.set_stylebox("panel", "HudPanel", hud)
	var bubble: StyleBoxFlat = _box(Palette.BACKGROUND_DEEP, Palette.OUTLINE, 1)
	bubble.content_margin_left = 30.0
	bubble.content_margin_right = 30.0
	bubble.content_margin_top = 12.0
	bubble.content_margin_bottom = 14.0
	theme.set_type_variation("BubblePanel", "PanelContainer")
	theme.set_stylebox("panel", "BubblePanel", bubble)
	var plate: StyleBoxFlat = _box(SLATE, Palette.OUTLINE_BRIGHT, 1)
	plate.set_content_margin_all(8.0)
	theme.set_type_variation("BoardPlate", "PanelContainer")
	theme.set_stylebox("panel", "BoardPlate", plate)
	var plain: StyleBoxFlat = plate.duplicate()
	plain.border_color = Palette.OUTLINE
	theme.set_type_variation("BoardPlain", "PanelContainer")
	theme.set_stylebox("panel", "BoardPlain", plain)
	# The tray is a piece of furniture (TrayBody): only the room inside its frame is given here.
	var tray: StyleBoxEmpty = StyleBoxEmpty.new()
	tray.set_content_margin_all(TRAY_FRAME)
	theme.set_type_variation("TrayPanel", "PanelContainer")
	theme.set_stylebox("panel", "TrayPanel", tray)
	var hint: StyleBoxFlat = _box(Color(Palette.SURFACE, 0.92), Palette.OUTLINE, 1)
	hint.content_margin_left = 16.0
	hint.content_margin_right = 4.0
	hint.content_margin_top = 6.0
	hint.content_margin_bottom = 8.0
	theme.set_type_variation("HintPanel", "PanelContainer")
	theme.set_stylebox("panel", "HintPanel", hint)
	theme.set_type_variation("RowPanel", "PanelContainer")
	theme.set_stylebox("panel", "RowPanel", row)

	var keycap: StyleBoxFlat = _box(Palette.SURFACE_RAISED, Palette.OUTLINE_BRIGHT, 1)
	keycap.bg_color = Palette.SURFACE
	keycap.content_margin_left = 14.0
	keycap.content_margin_right = 14.0
	keycap.content_margin_top = 3.0
	keycap.content_margin_bottom = 4.0
	theme.set_type_variation("KeycapPanel", "PanelContainer")
	theme.set_stylebox("panel", "KeycapPanel", keycap)

	var toast: StyleBoxFlat = _box(Palette.SURFACE_RAISED, Palette.ACCENT, 1)
	toast.content_margin_left = 36.0
	toast.content_margin_right = 36.0
	toast.content_margin_top = 18.0
	toast.content_margin_bottom = 18.0
	toast.shadow_color = Color(0.0, 0.0, 0.0, 0.5)
	toast.shadow_size = 20
	theme.set_type_variation("ToastPanel", "PanelContainer")
	theme.set_stylebox("panel", "ToastPanel", toast)

	var badge: StyleBoxFlat = _box(Color(Palette.ACCENT, 0.16), Palette.ACCENT, 1)
	badge.content_margin_left = 16.0
	badge.content_margin_right = 16.0
	badge.content_margin_top = 2.0
	badge.content_margin_bottom = 2.0
	theme.set_type_variation("BadgePanel", "PanelContainer")
	theme.set_stylebox("panel", "BadgePanel", badge)

	var line: StyleBoxLine = StyleBoxLine.new()
	line.color = Palette.OUTLINE
	line.thickness = 1
	theme.set_stylebox("separator", "HSeparator", line)
	theme.set_constant("separation", "HSeparator", 24)
	theme.set_constant("separation", "VBoxContainer", 14)
	theme.set_constant("separation", "HBoxContainer", 16)


static func _sliders(theme: Theme) -> void:
	var track: StyleBoxFlat = _bar(Palette.OUTLINE, 4)
	theme.set_stylebox("slider", "HSlider", track)
	theme.set_stylebox("grabber_area", "HSlider", _bar(Palette.OUTLINE_BRIGHT, 4))
	theme.set_stylebox("grabber_area_highlight", "HSlider", _bar(Palette.ACCENT, 4))
	theme.set_icon("grabber", "HSlider", ThemeIcons.knob(26, Palette.TEXT, Palette.SURFACE))
	var hot: Texture2D = ThemeIcons.knob(30, Palette.ACCENT, Palette.SURFACE)
	theme.set_icon("grabber_highlight", "HSlider", hot)
	theme.set_icon(
		"grabber_disabled", "HSlider", ThemeIcons.knob(26, Palette.OUTLINE, Palette.SURFACE)
	)


static func _switches(theme: Theme) -> void:
	var on: Texture2D = ThemeIcons.switch(true, Palette.ACCENT, Palette.ACCENT_TEXT)
	var off: Texture2D = ThemeIcons.switch(false, Palette.OUTLINE, Palette.TEXT_DIM)
	for name: String in ["checked", "checked_mirrored", "checked_disabled"]:
		theme.set_icon(name, "CheckButton", on)
	for name: String in ["unchecked", "unchecked_mirrored", "unchecked_disabled"]:
		theme.set_icon(name, "CheckButton", off)
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	empty.set_content_margin_all(6.0)
	for state: String in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
		theme.set_stylebox(state, "CheckButton", empty)
	var ring: StyleBoxFlat = _focus_ring(Palette.FOCUS)
	ring.set_expand_margin_all(2.0)
	theme.set_stylebox("focus", "CheckButton", ring)
	theme.set_color("font_pressed_color", "CheckButton", Palette.TEXT)
	theme.set_color("font_hover_pressed_color", "CheckButton", Palette.TEXT)


static func _scrolling(theme: Theme) -> void:
	var back: StyleBoxFlat = _bar(Color(Palette.OUTLINE, 0.35), 8)
	back.content_margin_left = 4.0
	back.content_margin_right = 4.0
	theme.set_stylebox("scroll", "VScrollBar", back)
	theme.set_stylebox("grabber", "VScrollBar", _bar(Palette.OUTLINE_BRIGHT, 8))
	theme.set_stylebox("grabber_highlight", "VScrollBar", _bar(Palette.TEXT_DIM, 8))
	theme.set_stylebox("grabber_pressed", "VScrollBar", _bar(Palette.ACCENT, 8))


static func _box(fill: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = border
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(RADIUS)
	box.content_margin_left = 36.0
	box.content_margin_right = 36.0
	box.content_margin_top = 16.0
	box.content_margin_bottom = 16.0
	box.anti_aliasing_size = 1.5
	return box


static func _focus_ring(color: Color) -> StyleBoxFlat:
	var ring: StyleBoxFlat = StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = color
	ring.set_border_width_all(3)
	ring.set_corner_radius_all(RADIUS + 2)
	ring.set_expand_margin_all(4.0)
	ring.anti_aliasing_size = 1.5
	return ring


static func _bar(color: Color, height: int) -> StyleBoxFlat:
	var bar: StyleBoxFlat = StyleBoxFlat.new()
	bar.bg_color = color
	bar.set_corner_radius_all(height / 2)
	bar.content_margin_top = float(height) * 0.5
	bar.content_margin_bottom = float(height) * 0.5
	return bar
