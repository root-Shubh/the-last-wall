## The central UI theme (SVTLW-117). Built from tokens.json, and set as the project theme in project.godot
## (gui/theme/custom = res://ui/theme/main_theme.tres), so every Control inherits it. UI scripts do not set colours,
## font sizes or style boxes themselves: they pick a theme type variation (for example "PrimaryButton") or read a token.
##
## Direction: near-black blue surfaces, one luminous cyan accent, hairline borders, a restrained glow on key actions,
## a white focus ring that is always visible for keyboard and controller play.
class_name UITheme
extends Theme

const TOKENS_PATH: String = "res://ui/theme/tokens.json"
const THEME_PATH: String = "res://ui/theme/main_theme.tres"

static var _tokens: Dictionary = {}


func _init() -> void:
	_build()


# ---------------------------------------------------------------- tokens

## The parsed tokens.json, cached.
static func tokens() -> Dictionary:
	if _tokens.is_empty():
		var resource: JSON = load(TOKENS_PATH) as JSON
		if resource != null and resource.data is Dictionary:
			_tokens = resource.data
	return _tokens


static func color(token: String) -> Color:
	return Color.html(str(tokens()["colors"][token]))


static func has_token(token: String) -> bool:
	return tokens().get("colors", {}).has(token)


static func font_size(token: String) -> int:
	return int(tokens()["type"][token])


static func spacing(token: String) -> int:
	return int(tokens()["spacing"][token])


static func radius(token: String) -> int:
	return int(tokens()["radius"][token])


static func border_width(token: String) -> int:
	return int(tokens()["border"][token])


## WCAG relative luminance of a colour (alpha ignored).
static func luminance(c: Color) -> float:
	var channels: Array[float] = [c.r, c.g, c.b]
	var lin: Array[float] = []
	for v: float in channels:
		lin.append(v / 12.92 if v <= 0.03928 else pow((v + 0.055) / 1.055, 2.4))
	return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]


## WCAG contrast ratio between two colours, 1.0 to 21.0.
static func contrast_ratio(a: Color, b: Color) -> float:
	var la: float = luminance(a)
	var lb: float = luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## Colour for one of the three chart series (1 to 3). Never used alone: charts also carry labels.
static func series_color(index: int) -> Color:
	return color("series_%d" % clampi(index, 1, 3))


## A stable accent for a speaker or other label, picked from the resource and series tokens.
static func palette_pick(key: String) -> Color:
	var names: Array[String] = ["series_1", "series_2", "series_3", "gold", "iron", "success", "wood", "accent"]
	return color(names[absi(key.hash()) % names.size()])


# ---------------------------------------------------------------- style box factories

static func box(fill: Color, border: Color, radius_token: String = "md", border_px: int = 1, pad_h: int = 14, pad_v: int = 8) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(border_px)
	style.set_corner_radius_all(radius(radius_token))
	style.content_margin_left = pad_h
	style.content_margin_right = pad_h
	style.content_margin_top = pad_v
	style.content_margin_bottom = pad_v
	style.anti_aliasing = true
	return style


static func panel_style(raised: bool = false) -> StyleBoxFlat:
	var fill: Color = color("surface_raised") if raised else color("surface")
	fill.a = 0.96
	return box(fill, color("border"), "md", 1, spacing("md"), spacing("md"))


static func focus_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = box(Color(0, 0, 0, 0), color("focus"), "md", border_width("focus"), 0, 0)
	style.draw_center = false
	style.expand_margin_left = 2
	style.expand_margin_right = 2
	style.expand_margin_top = 2
	style.expand_margin_bottom = 2
	return style


## state: "normal", "hover", "pressed", "disabled". kind: "default", "primary" or "danger".
static func button_style(state: String, kind: String = "default", pad_h: int = 14, pad_v: int = 8) -> StyleBoxFlat:
	var fill: Color
	var edge: Color
	match kind:
		"primary":
			fill = color("accent")
			edge = color("accent")
			match state:
				"hover":
					fill = color("accent_hover")
					edge = color("accent_hover")
				"pressed":
					fill = color("accent_pressed")
					edge = color("accent_pressed")
				"disabled":
					fill = color("surface")
					edge = color("border")
		"danger":
			fill = color("danger_fill")
			edge = color("danger")
			match state:
				"hover":
					fill = color("danger_fill").lightened(0.12)
				"pressed":
					fill = color("danger_fill").darkened(0.3)
				"disabled":
					fill = color("surface")
					edge = color("border")
		_:
			fill = color("surface_raised")
			edge = color("border_strong")
			match state:
				"hover":
					fill = color("surface_raised").lightened(0.08)
					edge = color("text_muted")
				"pressed":
					# Also the "on" state of toggle buttons: a faint accent wash and an accent edge.
					fill = color("bg").lerp(color("accent"), 0.18)
					edge = color("accent")
				"disabled":
					fill = color("surface")
					edge = color("border")
	var style: StyleBoxFlat = box(fill, edge, "md", 1, pad_h, pad_v)
	if kind == "primary" and state != "disabled":
		# The only glow in the UI: one restrained halo on the key action.
		style.shadow_color = color("accent_glow")
		style.shadow_size = int(tokens()["glow"]["size"])
	return style


static func progress_background() -> StyleBoxFlat:
	return box(color("bg"), color("border"), "sm", 1, 0, 0)


static func progress_fill(tone: String = "accent") -> StyleBoxFlat:
	return box(color(tone), color(tone), "sm", 0, 0, 0)


static func tooltip_style() -> StyleBoxFlat:
	return box(color("bg"), color("border_strong"), "sm", 1, spacing("sm"), spacing("xs"))


static func tab_style(selected: bool) -> StyleBoxFlat:
	var style: StyleBoxFlat = box(color("surface_raised") if selected else color("surface"), color("accent") if selected else color("border"), "sm", 1, spacing("md"), spacing("sm"))
	style.border_width_top = 2 if selected else 1
	return style


static func slider_track() -> StyleBoxFlat:
	var style: StyleBoxFlat = box(color("bg"), color("border_strong"), "sm", 1, 0, 0)
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	return style


static func slider_fill() -> StyleBoxFlat:
	var style: StyleBoxFlat = box(color("accent"), color("accent"), "sm", 0, 0, 0)
	style.content_margin_top = 3
	style.content_margin_bottom = 3
	return style


static func line_edit_style(focused: bool) -> StyleBoxFlat:
	var style: StyleBoxFlat = box(color("bg"), color("accent") if focused else color("border_strong"), "md", 2 if focused else 1, spacing("md"), spacing("sm"))
	return style


## Round slider handle, drawn once into an image so no art asset is needed.
static func grabber_icon(fill: Color) -> ImageTexture:
	var size: int = 18
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var centre: Vector2 = Vector2(size / 2.0, size / 2.0)
	for y: int in size:
		for x: int in size:
			var px: Color = fill
			px.a = clampf(8.5 - Vector2(x + 0.5, y + 0.5).distance_to(centre), 0.0, 1.0)
			image.set_pixel(x, y, px)
	return ImageTexture.create_from_image(image)


## Check box or radio icon, drawn once into an image. A checked box is filled with the accent and carries a tick.
static func toggle_icon(checked: bool, radio: bool, disabled: bool = false) -> ImageTexture:
	var size: int = 20
	var image: Image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	var edge: Color = color("border") if disabled else color("border_strong")
	var fill: Color = color("bg")
	if checked:
		fill = color("border_strong") if disabled else color("accent")
	var centre: Vector2 = Vector2(10.0, 10.0)
	for y: int in size:
		for x: int in size:
			var p: Vector2 = Vector2(x + 0.5, y + 0.5)
			var dist: float
			if radio:
				dist = p.distance_to(centre) - 9.5
			else:
				var q: Vector2 = (p - centre).abs() - Vector2(6.5, 6.5)
				dist = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - 3.0
			var px: Color = fill
			if dist > -1.5:
				px = edge
			px.a = clampf(0.5 - dist, 0.0, 1.0)
			if checked and dist < -1.5:
				var tick: float = minf(_segment_distance(p, Vector2(5.5, 10.5), Vector2(8.7, 13.8)), _segment_distance(p, Vector2(8.7, 13.8), Vector2(14.8, 6.8)))
				if tick < 1.8:
					px = color("on_accent")
					px.a = clampf(1.8 - tick, 0.0, 1.0)
			image.set_pixel(x, y, px)
	return ImageTexture.create_from_image(image)


static func _segment_distance(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: Vector2 = b - a
	var t: float = clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)


# ---------------------------------------------------------------- theme assembly

func _build() -> void:
	var text: Color = color("text")
	var muted: Color = color("text_muted")
	var body: int = font_size("body")
	default_font_size = body

	# Labels and their variations.
	set_color("font_color", "Label", text)
	set_color("font_outline_color", "Label", color("outline"))
	set_font_size("font_size", "Label", body)
	_variation("HeadingLabel", "Label", font_size("heading"), text)
	_variation("TitleLabel", "Label", font_size("title"), text)
	_variation("DisplayLabel", "Label", font_size("display"), color("accent"))
	_variation("MutedLabel", "Label", font_size("caption"), muted)
	_variation("OverlayLabel", "Label", body, text)
	set_constant("outline_size", "OverlayLabel", 4)
	_variation("DamageNumber", "Label", 20, text)
	set_constant("outline_size", "DamageNumber", 5)
	_variation("PortraitLabel", "Label", font_size("title"), color("on_accent"))
	_variation("ErrorLabel", "Label", body, color("danger"))
	_variation("DangerLabel", "Label", font_size("title"), color("danger"))

	# Buttons.
	_button_family("Button", "default")
	_button_family("PrimaryButton", "primary")
	_button_family("DangerButton", "danger")
	_button_family("MainMenuButton", "default", spacing("xl"), spacing("sm"))
	_button_family("CompactButton", "default", spacing("md"), spacing("xs"))

	# Panels.
	set_stylebox("panel", "Panel", panel_style())
	set_stylebox("panel", "PanelContainer", panel_style())
	_variation_box("RaisedPanel", "PanelContainer", panel_style(true))
	var backdrop: StyleBoxFlat = box(color("bg"), Color(0, 0, 0, 0), "sm", 0, 0, 0)
	_variation_box("ScreenBackdrop", "Panel", backdrop)
	_variation_box("Scrim", "Panel", box(color("scrim"), Color(0, 0, 0, 0), "sm", 0, 0, 0))
	var bar: StyleBoxFlat = box(color("surface"), color("border"), "sm", 0, spacing("md"), spacing("xs"))
	bar.border_width_bottom = 1
	bar.bg_color.a = 0.96
	_variation_box("HudBar", "PanelContainer", bar)
	var dock: StyleBoxFlat = box(color("surface"), color("border"), "sm", 0, spacing("md"), spacing("sm"))
	dock.border_width_top = 1
	dock.bg_color.a = 0.96
	_variation_box("Dock", "PanelContainer", dock)
	var alert: StyleBoxFlat = box(color("danger_fill"), color("danger"), "md", 1, spacing("xl"), spacing("xl"))
	alert.shadow_color = Color(color("danger"), 0.2)
	alert.shadow_size = 8
	_variation_box("AlertPanel", "PanelContainer", alert)

	# Progress bars.
	set_stylebox("background", "ProgressBar", progress_background())
	set_stylebox("fill", "ProgressBar", progress_fill())
	set_color("font_color", "ProgressBar", text)
	set_color("font_outline_color", "ProgressBar", color("outline"))
	set_constant("outline_size", "ProgressBar", 3)
	set_font_size("font_size", "ProgressBar", font_size("caption"))
	set_type_variation("WallBar", "ProgressBar")
	set_stylebox("background", "WallBar", progress_background())
	set_stylebox("fill", "WallBar", progress_fill("success"))
	set_type_variation("ChartBar", "ProgressBar")
	set_stylebox("background", "ChartBar", box(color("bg"), color("bg"), "sm", 0, 0, 0))
	set_stylebox("fill", "ChartBar", progress_fill("series_1"))
	set_type_variation("ChartBar2", "ProgressBar")
	set_stylebox("background", "ChartBar2", box(color("bg"), color("bg"), "sm", 0, 0, 0))
	set_stylebox("fill", "ChartBar2", progress_fill("series_2"))

	# Tooltips.
	set_stylebox("panel", "TooltipPanel", tooltip_style())
	set_color("font_color", "TooltipLabel", text)
	set_font_size("font_size", "TooltipLabel", font_size("caption"))

	# Tabs.
	for type_name: String in ["TabContainer", "TabBar"]:
		set_stylebox("tab_selected", type_name, tab_style(true))
		set_stylebox("tab_unselected", type_name, tab_style(false))
		set_stylebox("tab_hovered", type_name, tab_style(false))
		set_stylebox("tab_disabled", type_name, tab_style(false))
		set_stylebox("tab_focus", type_name, focus_style())
		set_color("font_selected_color", type_name, color("accent"))
		set_color("font_unselected_color", type_name, muted)
		set_color("font_hovered_color", type_name, text)
		set_color("font_disabled_color", type_name, color("text_disabled"))
	set_stylebox("panel", "TabContainer", panel_style())

	# Sliders.
	for type_name: String in ["HSlider", "VSlider"]:
		set_stylebox("slider", type_name, slider_track())
		set_stylebox("grabber_area", type_name, slider_fill())
		set_stylebox("grabber_area_highlight", type_name, slider_fill())
		set_icon("grabber", type_name, grabber_icon(color("accent")))
		set_icon("grabber_highlight", type_name, grabber_icon(color("accent_hover")))
		set_icon("grabber_disabled", type_name, grabber_icon(color("border_strong")))
	set_stylebox("focus", "HSlider", focus_style())

	# Check boxes and radio buttons.
	for type_name: String in ["CheckBox", "CheckButton"]:
		var empty: StyleBoxEmpty = StyleBoxEmpty.new()
		empty.content_margin_top = spacing("xs")
		empty.content_margin_bottom = spacing("xs")
		for state: String in ["normal", "hover", "pressed", "disabled", "hover_pressed"]:
			set_stylebox(state, type_name, empty)
		set_stylebox("focus", type_name, focus_style())
		set_icon("checked", type_name, toggle_icon(true, false))
		set_icon("unchecked", type_name, toggle_icon(false, false))
		set_icon("checked_disabled", type_name, toggle_icon(true, false, true))
		set_icon("unchecked_disabled", type_name, toggle_icon(false, false, true))
		set_icon("radio_checked", type_name, toggle_icon(true, true))
		set_icon("radio_unchecked", type_name, toggle_icon(false, true))
		set_color("font_color", type_name, text)
		set_color("font_hover_color", type_name, color("accent_hover"))
		set_color("font_pressed_color", type_name, text)
		set_color("font_hover_pressed_color", type_name, color("accent_hover"))
		set_color("font_focus_color", type_name, text)
		set_color("font_disabled_color", type_name, color("text_disabled"))
		set_constant("h_separation", type_name, spacing("md"))

	# Text input.
	set_stylebox("normal", "LineEdit", line_edit_style(false))
	set_stylebox("focus", "LineEdit", line_edit_style(true))
	set_stylebox("read_only", "LineEdit", line_edit_style(false))
	set_color("font_color", "LineEdit", text)
	set_color("font_placeholder_color", "LineEdit", muted)
	set_color("caret_color", "LineEdit", color("accent"))
	set_color("selection_color", "LineEdit", color("accent_glow"))

	# Scrolling and separators.
	for type_name: String in ["VScrollBar", "HScrollBar"]:
		set_stylebox("scroll", type_name, box(color("bg"), color("bg"), "sm", 0, 3, 3))
		set_stylebox("grabber", type_name, box(color("border_strong"), color("border_strong"), "sm", 0, 3, 3))
		set_stylebox("grabber_highlight", type_name, box(color("accent"), color("accent"), "sm", 0, 3, 3))
		set_stylebox("grabber_pressed", type_name, box(color("accent_hover"), color("accent_hover"), "sm", 0, 3, 3))
	var line: StyleBoxLine = StyleBoxLine.new()
	line.color = color("border")
	line.thickness = 1
	set_stylebox("separator", "HSeparator", line)
	set_constant("separation", "HSeparator", spacing("md"))

	# Container spacing.
	set_constant("separation", "VBoxContainer", spacing("sm"))
	set_constant("separation", "HBoxContainer", spacing("sm"))


func _variation(variation_name: String, base: String, size: int, tint: Color) -> void:
	set_type_variation(variation_name, base)
	set_font_size("font_size", variation_name, size)
	set_color("font_color", variation_name, tint)


func _variation_box(variation_name: String, base: String, style: StyleBox) -> void:
	set_type_variation(variation_name, base)
	set_stylebox("panel", variation_name, style)


func _button_family(type_name: String, kind: String, pad_h: int = 14, pad_v: int = 8) -> void:
	if type_name != "Button":
		set_type_variation(type_name, "Button")
	for state: String in ["normal", "hover", "pressed", "disabled"]:
		set_stylebox(state, type_name, button_style(state, kind, pad_h, pad_v))
	set_stylebox("hover_pressed", type_name, button_style("pressed", kind, pad_h, pad_v))
	set_stylebox("focus", type_name, focus_style())
	var ink: Color = color("on_accent") if kind == "primary" else color("text")
	set_color("font_color", type_name, ink)
	set_color("font_hover_color", type_name, ink)
	set_color("font_pressed_color", type_name, ink)
	set_color("font_hover_pressed_color", type_name, ink)
	set_color("font_focus_color", type_name, ink)
	set_color("font_disabled_color", type_name, color("text_disabled"))
	set_color("font_outline_color", type_name, color("outline"))
	set_font_size("font_size", type_name, font_size("body"))
	set_constant("h_separation", type_name, spacing("sm"))
