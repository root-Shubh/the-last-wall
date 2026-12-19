## Credits screen (SVTLW-43). A plain panel with the credits text and a Back button.
class_name CreditsScreen
extends CanvasLayer

signal closed

const CREDITS_TEXT: String = "THE LAST WALL\n\nA fortress defence game.\n\nDesign, code and placeholder art: the development team.\nMusic and sound: placeholder, to be replaced.\n\nThank you for playing."

var _built: bool = false
var _back: Button = null


func build() -> void:
	if _built:
		return
	_built = true
	layer = 30
	var column: VBoxContainer = ScreenKit.begin(self, "Credits", 520)
	column.add_theme_constant_override("separation", UITheme.spacing("xl"))
	var text: Label = Label.new()
	text.text = CREDITS_TEXT
	text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size = Vector2(440.0, 0.0)
	column.add_child(text)
	var back: Button = Button.new()
	back.text = "Back"
	back.theme_type_variation = "PrimaryButton"
	back.custom_minimum_size = Vector2(200.0, 40.0)
	back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void:
		visible = false
		closed.emit())
	column.add_child(back)
	_back = back
	visible = false


func open() -> void:
	build()
	visible = true
	_back.grab_focus.call_deferred()
