## Shared frame for the full-screen menus (SVTLW-117): near-black backdrop, a centred raised panel, a title and
## an accent rule. Options, credits and character select all start here, so they look and behave alike.
class_name ScreenKit
extends RefCounted


## Adds the frame to a screen layer and returns the column to fill with controls.
static func begin(screen: CanvasLayer, title_text: String, width: int, scrim: bool = false) -> VBoxContainer:
	var backdrop: Panel = Panel.new()
	backdrop.theme_type_variation = "Scrim" if scrim else "ScreenBackdrop"
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(backdrop)
	var centre: CenterContainer = CenterContainer.new()
	centre.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(centre)
	var panel: PanelContainer = PanelContainer.new()
	panel.theme_type_variation = "RaisedPanel"
	panel.custom_minimum_size = Vector2(width, 0.0)
	centre.add_child(panel)
	var outer: VBoxContainer = VBoxContainer.new()
	outer.add_theme_constant_override("separation", UITheme.spacing("lg"))
	panel.add_child(outer)
	var title: Label = Label.new()
	title.text = title_text
	title.theme_type_variation = "TitleLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	outer.add_child(title)
	outer.add_child(UIGlyph.rule(width / 2))
	var column: VBoxContainer = VBoxContainer.new()
	outer.add_child(column)
	return column
