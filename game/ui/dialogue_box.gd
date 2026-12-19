## Dialogue box (SVTLW-99, builds on SVTLW-40). Shows the speaker and text of the line the
## DialogueManager is on. Enter or Space advances. Escape skips the whole sequence.
class_name DialogueBox
extends CanvasLayer

var manager: DialogueManager = null
var _speaker: Label
var _text: Label
var _portrait: ColorRect
var _portrait_initial: Label
var _panel: PanelContainer
var _built: bool = false


func build() -> void:
	if _built:
		return
	_built = true
	layer = 25
	_panel = PanelContainer.new()
	_panel.theme_type_variation = "RaisedPanel"
	_panel.position = Vector2(140.0, 484.0)
	_panel.custom_minimum_size = Vector2(1000.0, 128.0)
	add_child(_panel)
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", UITheme.spacing("lg"))
	_panel.add_child(row)
	# Placeholder portrait until the art pass (SVTLW-86): a coloured block with the speaker's initial.
	_portrait = ColorRect.new()
	_portrait.custom_minimum_size = Vector2(96.0, 96.0)
	row.add_child(_portrait)
	_portrait_initial = Label.new()
	_portrait_initial.theme_type_variation = "PortraitLabel"
	_portrait_initial.set_anchors_preset(Control.PRESET_FULL_RECT)
	_portrait_initial.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_portrait_initial.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_portrait.add_child(_portrait_initial)
	var column: VBoxContainer = VBoxContainer.new()
	row.add_child(column)
	_speaker = Label.new()
	_speaker.theme_type_variation = "HeadingLabel"
	column.add_child(_speaker)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size = Vector2(840.0, 56.0)
	column.add_child(_text)
	var hint: Label = Label.new()
	hint.text = "Enter: next    Esc: skip"
	hint.theme_type_variation = "MutedLabel"
	column.add_child(hint)
	hide()


func bind(dialogue: DialogueManager) -> void:
	build()
	manager = dialogue
	dialogue.line_shown.connect(_on_line)
	dialogue.sequence_finished.connect(func(_id: String) -> void: hide())


func _on_line(speaker: String, text: String, _choices: PackedStringArray) -> void:
	show()
	_speaker.text = speaker
	_text.text = text
	_portrait.color = _colour_for(speaker)
	_portrait_initial.text = speaker.substr(0, 1).to_upper()


## A stable colour per speaker, so each character keeps the same block.
func _colour_for(speaker: String) -> Color:
	return UITheme.palette_pick(speaker)


func _unhandled_input(event: InputEvent) -> void:
	if manager == null or not manager.is_playing() or not visible:
		return
	if event.is_action_pressed("ui_accept"):
		manager.advance()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("ui_cancel"):
		manager.skip()
		get_viewport().set_input_as_handled()
