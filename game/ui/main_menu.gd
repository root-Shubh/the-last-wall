## Main menu (SVTLW-43). M1 enables Continue, New Game, Settings, Credits and Exit. The other
## entries are listed but disabled until their milestone, so the menu layout is final from day one.
class_name MainMenu
extends CanvasLayer

signal character_select_requested
signal new_game_started(character_id: String, display_name: String)
signal continue_requested
signal settings_requested
signal credits_requested
signal exit_requested

## label -> milestone that enables it. Empty string means enabled in M1.
const ENTRIES: Array[Array] = [
	["Continue", ""],
	["New Game", ""],
	["Campaign", "M5"],
	["Endless Siege", "M5"],
	["Challenges", "M5"],
	["Achievements", "M5"],
	["Statistics", "M5"],
	["Settings", ""],
	["Credits", ""],
	["Exit", ""],
]

var game_state: Node = null
var dialogue: DialogueManager = null
var saves: Node = null
var _buttons: Dictionary = {}


## Builds the buttons. Safe to call more than once.
func build() -> void:
	if not _buttons.is_empty():
		return
	layer = 20
	var backdrop: Panel = Panel.new()
	backdrop.theme_type_variation = "ScreenBackdrop"
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_CENTER)
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.grow_vertical = Control.GROW_DIRECTION_BOTH
	column.custom_minimum_size = Vector2(320.0, 0.0)
	column.add_theme_constant_override("separation", UITheme.spacing("xs") + 2)
	add_child(column)
	var title: Label = Label.new()
	title.text = "THE LAST WALL"
	title.theme_type_variation = "DisplayLabel"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var subtitle: Label = Label.new()
	subtitle.text = "Hold the line. Wave after wave."
	subtitle.theme_type_variation = "MutedLabel"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(subtitle)
	column.add_child(UIGlyph.rule(320))
	var gap: Control = Control.new()
	gap.custom_minimum_size = Vector2(0.0, UITheme.spacing("md"))
	column.add_child(gap)
	for entry: Array in ENTRIES:
		var label: String = entry[0]
		var button: Button = Button.new()
		button.text = label
		button.theme_type_variation = "MainMenuButton"
		button.disabled = not is_enabled(label)
		if button.disabled:
			button.tooltip_text = "Coming in %s" % entry[1]
		button.pressed.connect(func() -> void: _on_pressed(label))
		column.add_child(button)
		_buttons[label] = button
	var version: Label = Label.new()
	version.text = "v%s" % ProjectSettings.get_setting("application/config/version", "")
	version.theme_type_variation = "MutedLabel"
	version.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	version.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version.grow_vertical = Control.GROW_DIRECTION_BEGIN
	version.offset_right = -UITheme.spacing("lg")
	version.offset_bottom = -UITheme.spacing("md")
	add_child(version)
	visibility_changed.connect(focus_first)
	focus_first()


## Puts keyboard and controller focus on the first enabled entry, so the menu is usable without a mouse.
func focus_first() -> void:
	if not visible:
		return
	for entry: Array in ENTRIES:
		var button: Button = _buttons.get(entry[0], null)
		if is_instance_valid(button) and not button.disabled and button.is_inside_tree():
			button.grab_focus.call_deferred()
			return


func is_enabled(label: String) -> bool:
	for entry: Array in ENTRIES:
		if entry[0] == label:
			if entry[1] != "":
				return false
			if label == "Continue":
				return has_save()
			return true
	return false


func has_save() -> bool:
	return saves != null and saves.has_save()


func button_labels() -> Array[String]:
	var labels: Array[String] = []
	for entry: Array in ENTRIES:
		labels.append(entry[0])
	return labels


## Starts a new game with the chosen character. Returns false if the choice is invalid.
func start_new_game(character_id: String, display_name: String) -> bool:
	if not NewGameFlow.start(game_state, dialogue, character_id, display_name):
		return false
	new_game_started.emit(character_id, display_name)
	return true


func _on_pressed(label: String) -> void:
	match label:
		"Continue":
			continue_requested.emit()
		"New Game":
			character_select_requested.emit()
		"Settings":
			settings_requested.emit()
		"Credits":
			credits_requested.emit()
		"Exit":
			exit_requested.emit()
