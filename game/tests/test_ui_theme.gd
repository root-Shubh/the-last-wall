## Headless tests for the central UI theme (SVTLW-117): tokens, theme assembly, contrast, and the rule that UI scripts
## take their look from the theme.
## Run: godot --headless --path game -s res://tests/test_ui_theme.gd
extends SceneTree

var _failures: int = 0

## Constructs a UI script may not use: colours, style boxes and font sizes come from the theme and its tokens.
const FORBIDDEN: Array[String] = [
	"Color(", "Color.", "StyleBoxFlat", "StyleBoxEmpty", "StyleBoxLine",
	"add_theme_color_override", "add_theme_stylebox_override", "add_theme_font_size_override",
]


func _initialize() -> void:
	_test_tokens()
	_test_project_wiring()
	_test_theme_parts()
	_test_contrast()
	_test_focus_and_states()
	_test_no_hard_coded_styling()
	_test_stats_chart()
	_test_screens_use_theme()
	print("RESULT: %s (%d failure(s))" % ["PASS" if _failures == 0 else "FAIL", _failures])
	quit(0 if _failures == 0 else 1)


func _check(condition: bool, label: String) -> void:
	if condition:
		print("  ok   - %s" % label)
	else:
		_failures += 1
		print("  FAIL - %s" % label)


func _test_tokens() -> void:
	print("tokens")
	var tokens: Dictionary = UITheme.tokens()
	_check(not tokens.is_empty(), "tokens.json loads")
	for section: String in ["colors", "type", "spacing", "radius", "border", "glow", "contrast"]:
		_check(tokens.has(section), "tokens has a %s section" % section)
	for name: String in ["bg", "surface", "surface_raised", "border", "border_strong", "text", "text_muted", "text_disabled", "accent", "accent_hover", "accent_pressed", "on_accent", "focus", "danger", "warning", "success", "series_1", "series_2", "series_3"]:
		_check(tokens["colors"].has(name), "colour token %s exists" % name)
	var valid_colours: bool = true
	for name: String in tokens["colors"]:
		if not str(tokens["colors"][name]).is_valid_html_color():
			valid_colours = false
			print("  bad colour: ", name)
	_check(valid_colours, "every colour token is a valid hex colour")
	_check(UITheme.font_size("body") >= 14 and UITheme.font_size("display") > UITheme.font_size("title") and UITheme.font_size("title") > UITheme.font_size("heading") and UITheme.font_size("heading") > UITheme.font_size("body"), "type scale rises from body to display")
	_check(UITheme.spacing("xs") < UITheme.spacing("sm") and UITheme.spacing("sm") < UITheme.spacing("md") and UITheme.spacing("md") < UITheme.spacing("lg"), "spacing scale rises")
	_check(UITheme.color("series_1") != UITheme.color("series_2") and UITheme.color("series_2") != UITheme.color("series_3"), "chart series colours are distinct")


func _test_project_wiring() -> void:
	print("project wiring")
	var path: String = str(ProjectSettings.get_setting("gui/theme/custom", ""))
	_check(path == UITheme.THEME_PATH, "project theme is %s" % UITheme.THEME_PATH)
	var loaded: Theme = load(path) as Theme
	_check(loaded != null and loaded is UITheme, "the project theme loads as a UITheme")
	_check(str(ProjectSettings.get_setting("display/window/stretch/mode")) == "canvas_items", "UI scales with the window (canvas_items stretch)")
	_check(str(ProjectSettings.get_setting("display/window/stretch/aspect")) == "keep", "aspect is kept, so 800x600 letterboxes instead of clipping")


func _test_theme_parts() -> void:
	print("theme parts")
	var theme: UITheme = UITheme.new()
	for state: String in ["normal", "hover", "pressed", "disabled", "focus"]:
		_check(theme.has_stylebox(state, "Button"), "Button has a %s style" % state)
	_check(theme.has_stylebox("panel", "PanelContainer") and theme.has_stylebox("panel", "Panel"), "panels have a style")
	_check(theme.has_stylebox("background", "ProgressBar") and theme.has_stylebox("fill", "ProgressBar"), "progress bars have background and fill")
	_check(theme.has_stylebox("panel", "TooltipPanel") and theme.has_color("font_color", "TooltipLabel"), "tooltips are styled")
	_check(theme.has_stylebox("tab_selected", "TabContainer") and theme.has_stylebox("tab_unselected", "TabBar"), "tabs are styled")
	_check(theme.has_stylebox("slider", "HSlider") and theme.has_stylebox("grabber_area", "HSlider") and theme.has_icon("grabber", "HSlider"), "sliders are styled")
	_check(theme.has_icon("checked", "CheckBox") and theme.has_icon("unchecked", "CheckBox") and theme.has_stylebox("focus", "CheckBox"), "check boxes are styled")
	_check(theme.has_stylebox("normal", "LineEdit") and theme.has_stylebox("focus", "LineEdit"), "text fields are styled")
	for variation: String in ["PrimaryButton", "DangerButton", "MainMenuButton", "CompactButton", "HeadingLabel", "TitleLabel", "DisplayLabel", "MutedLabel", "OverlayLabel", "DamageNumber", "ErrorLabel", "RaisedPanel", "HudBar", "Dock", "AlertPanel", "ScreenBackdrop", "Scrim", "WallBar", "ChartBar", "ChartBar2"]:
		_check(theme.get_type_variation_base(variation) != &"", "variation %s is defined" % variation)
	_check(UITheme.button_style("normal", "primary").shadow_size > 0 and UITheme.button_style("normal").shadow_size == 0, "only the primary action glows")


func _test_contrast() -> void:
	print("contrast")
	_check(absf(UITheme.contrast_ratio(Color.BLACK, Color.WHITE) - 21.0) < 0.01, "contrast of black on white is 21")
	var pairs: Array = UITheme.tokens()["contrast"]["pairs"]
	_check(pairs.size() >= 20, "the contrast table covers the main pairs")
	var seen_text: bool = false
	var seen_ui: bool = false
	for pair: Array in pairs:
		var ratio: float = UITheme.contrast_ratio(UITheme.color(pair[0]), UITheme.color(pair[1]))
		var minimum: float = float(pair[2])
		_check(ratio >= minimum, "%s on %s is %.2f:1 (needs %.1f)" % [pair[0], pair[1], ratio, minimum])
		seen_text = seen_text or minimum >= 4.5
		seen_ui = seen_ui or minimum >= 3.0
	_check(seen_text and seen_ui, "both the 4.5:1 text and 3:1 UI thresholds are asserted")
	# The text ink the theme actually applies is covered by the table.
	var theme: UITheme = UITheme.new()
	_check(theme.get_color("font_color", "Label") == UITheme.color("text"), "labels use the text token")
	_check(theme.get_color("font_color", "PrimaryButton") == UITheme.color("on_accent"), "primary buttons use the on-accent ink")
	# Damage numbers sit on the battlefield, so they carry an outline in a very dark token.
	_check(theme.get_constant("outline_size", "DamageNumber") >= 4, "damage numbers have a thick outline")
	_check(UITheme.contrast_ratio(UITheme.color("text"), UITheme.color("outline")) >= 7.0, "damage number text on its outline is at least 7:1")


func _test_focus_and_states() -> void:
	print("focus and states")
	var focus: StyleBoxFlat = UITheme.focus_style()
	_check(focus.border_width_left >= 2 and not focus.draw_center, "the focus ring is a 2px outline that keeps the button visible")
	_check(UITheme.contrast_ratio(focus.border_color, UITheme.color("surface")) >= 3.0, "the focus ring has 3:1 against surfaces")
	var theme: UITheme = UITheme.new()
	_check(theme.get_stylebox("focus", "Button") != null and theme.get_stylebox("focus", "PrimaryButton") != null, "every button kind has a focus style")
	var normal: Color = UITheme.button_style("normal").bg_color
	var disabled: Color = UITheme.button_style("disabled").bg_color
	_check(normal != disabled, "disabled buttons look different from enabled ones")
	_check(UITheme.button_style("hover").border_color != UITheme.button_style("normal").border_color, "hover changes the button edge")
	_check(UITheme.button_style("pressed", "primary").bg_color != UITheme.button_style("normal", "primary").bg_color, "pressed changes the primary button fill")


func _test_no_hard_coded_styling() -> void:
	print("no hard-coded styling in UI scripts")
	var dir: DirAccess = DirAccess.open("res://ui")
	var files: PackedStringArray = dir.get_files()
	_check(files.size() >= 11, "found the UI scripts")
	var offenders: int = 0
	for file: String in files:
		if not file.ends_with(".gd"):
			continue
		var lines: PackedStringArray = FileAccess.get_file_as_string("res://ui/" + file).split("\n")
		for index: int in lines.size():
			var line: String = lines[index].strip_edges()
			if line.begins_with("#") or line.begins_with("##"):
				continue
			var code: String = line.split("#")[0]
			for token: String in FORBIDDEN:
				if code.contains(token):
					offenders += 1
					print("  %s:%d uses %s" % [file, index + 1, token])
	_check(offenders == 0, "no UI script sets colours, style boxes or font sizes itself")


func _test_stats_chart() -> void:
	print("stats chart")
	var stats: StatsTracker = StatsTracker.new()
	stats.damage_dealt = 800
	stats.damage_received = 200
	var screen: StatsScreen = StatsScreen.new()
	root.add_child(screen)
	screen.build(stats, Achievements.new())
	var bars: Array[ProgressBar] = []
	var names: Array[String] = []
	_collect(screen, bars, names)
	_check(bars.size() == 2, "the chart has two series (at most four allowed)")
	_check(bars.size() == 2 and bars[0].value == 800.0 and bars[1].value == 200.0 and bars[0].max_value == bars[1].max_value, "both bars share one scale")
	_check(bars.size() == 2 and bars[0].custom_minimum_size.y <= 8.0, "bars are thin marks")
	_check(names.has("Dealt") and names.has("Received"), "each series is labelled in text, not by colour alone")
	_check(screen.get_label_texts().has("Damage dealt: 800"), "the same numbers are available as text lines")
	_check(UITheme.series_color(1) != UITheme.series_color(2), "series use different colours as well as different labels")
	screen.free()


func _collect(node: Node, bars: Array[ProgressBar], names: Array[String]) -> void:
	if node is ProgressBar:
		bars.append(node)
	if node is Label and (node as Label).theme_type_variation == "MutedLabel":
		names.append((node as Label).text)
	for child: Node in node.get_children():
		_collect(child, bars, names)


func _test_screens_use_theme() -> void:
	print("screens build with theme variations")
	var options: OptionsScreen = OptionsScreen.new()
	root.add_child(options)
	options.build()
	var credits: CreditsScreen = CreditsScreen.new()
	root.add_child(credits)
	credits.build()
	var picker: CharacterSelect = CharacterSelect.new()
	root.add_child(picker)
	picker.build()
	var menu: MainMenu = MainMenu.new()
	root.add_child(menu)
	menu.build()
	var theme: UITheme = UITheme.new()
	for screen: CanvasLayer in [options, credits, picker, menu]:
		var unthemed: int = _count_unknown_variations(screen, theme)
		_check(unthemed == 0, "%s only uses defined theme variations" % screen.get_class())
		screen.free()


func _count_unknown_variations(node: Node, theme: Theme) -> int:
	var count: int = 0
	if node is Control and (node as Control).theme_type_variation != &"":
		if theme.get_type_variation_base((node as Control).theme_type_variation) == &"":
			count += 1
			print("  unknown variation ", (node as Control).theme_type_variation)
	for child: Node in node.get_children():
		count += _count_unknown_variations(child, theme)
	return count
