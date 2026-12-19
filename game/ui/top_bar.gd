## Top bar HUD (SVTLW-28). Shows gold, wood, stone, iron, research points, current wave,
## wall health and game speed, and provides pause and 1x, 2x, 3x controls.
## Wood, stone and iron follow GameState (SVTLW-56). Research is still a placeholder until M2.
class_name TopBar
extends CanvasLayer

const PLACEHOLDER: String = "--"

var _gold_label: Label
var _wood_label: Label
var _stone_label: Label
var _iron_label: Label
var _production_label: Label
var _research_label: Label
var _wave_label: Label
var _wall_label: Label
var _speed_label: Label
var _wall_bar: ProgressBar
var _pause_button: Button
var _speed_buttons: Dictionary = {}  # speed -> Button
var _clock: SimulationClock = null
var _built: bool = false


## Builds the labels and buttons once. Safe to call more than once.
func build() -> void:
	if _built:
		return
	_built = true
	layer = 10
	var strip: PanelContainer = PanelContainer.new()
	strip.theme_type_variation = "HudBar"
	strip.set_anchors_preset(Control.PRESET_TOP_WIDE)
	add_child(strip)
	var bar: HBoxContainer = HBoxContainer.new()
	bar.add_theme_constant_override("separation", UITheme.spacing("lg"))
	strip.add_child(bar)

	# Each resource has its own shape and colour, so it never relies on colour alone.
	_gold_label = _chip(bar, UIGlyph.Shape.DIAMOND, "gold", "Gold 0")
	_wood_label = _chip(bar, UIGlyph.Shape.SQUARE, "wood", "Wood 0")
	_stone_label = _chip(bar, UIGlyph.Shape.HEXAGON, "stone", "Stone 0")
	_iron_label = _chip(bar, UIGlyph.Shape.TRIANGLE, "iron", "Iron 0")
	_production_label = _label(bar, "Prod W 0.0 S 0.0 I 0.0", "MutedLabel")
	_research_label = _label(bar, "Research %s" % PLACEHOLDER, "MutedLabel")
	_wave_label = _label(bar, "Wave 0")
	_wall_label = _label(bar, "Wall --")
	_wall_bar = ProgressBar.new()
	_wall_bar.theme_type_variation = "WallBar"
	_wall_bar.show_percentage = false
	_wall_bar.custom_minimum_size = Vector2(96.0, 8.0)
	_wall_bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_wall_bar.value = 0.0
	bar.add_child(_wall_bar)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)
	_speed_label = _label(bar, "Speed 1x", "MutedLabel")

	_pause_button = _button(bar, "Pause", func() -> void: toggle_pause())
	_pause_button.toggle_mode = true
	for speed: int in [1, 2, 3]:
		var speed_button: Button = _button(bar, "%dx" % speed, func() -> void: set_speed(speed))
		speed_button.toggle_mode = true
		_speed_buttons[speed] = speed_button
	_speed_buttons[1].set_pressed_no_signal(true)


## Connects to the game systems. Call after build() so the labels exist.
func bind(game_state: Node, clock: SimulationClock, waves: WaveManager, wall: WallManager) -> void:
	build()
	_clock = clock
	game_state.resources_changed.connect(func(gold: int) -> void: _gold_label.text = "Gold %d" % gold)
	game_state.wall_health_changed.connect(func(health: int) -> void: _show_wall(health, game_state.wall_max_health))
	game_state.materials_changed.connect(func(wood: int, stone: int, iron: int) -> void:
		_wood_label.text = "Wood %d" % wood
		_stone_label.text = "Stone %d" % stone
		_iron_label.text = "Iron %d" % iron)
	waves.wave_started.connect(func(number: int) -> void: _wave_label.text = "Wave %d" % number)
	clock.speed_changed.connect(func(_s: int) -> void: _refresh_speed())
	clock.paused_changed.connect(func(_p: bool) -> void: _refresh_speed())
	_gold_label.text = "Gold %d" % game_state.gold
	_wood_label.text = "Wood %d" % game_state.wood
	_stone_label.text = "Stone %d" % game_state.stone
	_iron_label.text = "Iron %d" % game_state.iron
	_show_wall(game_state.wall_health, game_state.wall_max_health)
	_refresh_speed()


## Connects the per-tick production readout (SVTLW-55). Call after build() or let this call it.
func bind_production(manager: ProductionManager) -> void:
	build()
	manager.rates_changed.connect(show_production)
	show_production(manager.production_per_tick_for("wood"), manager.production_per_tick_for("stone"), manager.production_per_tick_for("iron"))


func show_production(wood_rate: float, stone_rate: float, iron_rate: float) -> void:
	build()
	_production_label.text = "Prod W %.1f S %.1f I %.1f" % [wood_rate, stone_rate, iron_rate]


func set_speed(value: int) -> void:
	if _clock == null:
		return
	_clock.set_speed(value)
	_clock.set_paused(false)


func toggle_pause() -> void:
	if _clock == null:
		return
	_clock.toggle_pause()


func speed_text() -> String:
	return _speed_label.text


func _show_wall(health: int, max_health: int) -> void:
	_wall_label.text = "Wall %d / %d" % [health, max_health]
	_wall_bar.max_value = maxf(float(max_health), 1.0)
	_wall_bar.value = float(health)


func _refresh_speed() -> void:
	if _clock == null:
		return
	_pause_button.set_pressed_no_signal(_clock.paused)
	for speed: int in _speed_buttons:
		var active: bool = speed == _clock.speed and not _clock.paused
		(_speed_buttons[speed] as Button).set_pressed_no_signal(active)
	_speed_label.text = "Paused" if _clock.paused else "Speed %dx" % _clock.speed


func _label(parent: Node, text: String, variation: String = "") -> Label:
	var label: Label = Label.new()
	label.text = text
	if variation != "":
		label.theme_type_variation = variation
	parent.add_child(label)
	return label


## A resource readout: a small shape icon followed by its label.
func _chip(parent: Node, shape: UIGlyph.Shape, tone: String, text: String) -> Label:
	var chip: HBoxContainer = HBoxContainer.new()
	chip.add_theme_constant_override("separation", UITheme.spacing("sm"))
	parent.add_child(chip)
	chip.add_child(UIGlyph.make(shape, tone))
	return _label(chip, text)


func _button(parent: Node, text: String, action: Callable) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.theme_type_variation = "CompactButton"
	button.pressed.connect(action)
	parent.add_child(button)
	return button
