## Stats and achievements screen (SVTLW-78). Built in code and not yet wired into the battlefield.
## Call build() with the stats and achievements to show, then refresh() after they change.
class_name StatsScreen
extends CanvasLayer

var _stats: StatsTracker = null
var _achievements: Achievements = null
var _content: VBoxContainer = null
var _labels: Array[Label] = []
var _extras: Array[Control] = []
var _built: bool = false


func build(stats: StatsTracker, achievements: Achievements) -> void:
	_stats = stats
	_achievements = achievements
	if _built:
		refresh()
		return
	_built = true
	layer = 20
	var column: VBoxContainer = ScreenKit.begin(self, "Statistics", 920, true)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(880.0, 440.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_content = VBoxContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_theme_constant_override("separation", UITheme.spacing("sm"))
	scroll.add_child(_content)
	refresh()


## Rewrites every label from the current stats and unlock state.
func refresh() -> void:
	if _content == null or _stats == null:
		return
	for node: Control in _labels:
		_content.remove_child(node)
		node.free()
	_labels.clear()
	for node: Control in _extras:
		_content.remove_child(node)
		node.free()
	_extras.clear()
	_add_line("Total kills: %d" % _stats.total_kills)
	_add_line("Waves survived: %d (highest %d)" % [_stats.waves_survived, _stats.highest_wave])
	_add_line("Resources earned: %d" % _stats.resources_earned)
	_add_line("Damage dealt: %d" % _stats.damage_dealt)
	_add_line("Damage received: %d" % _stats.damage_received)
	_add_line("Highest single hit: %d" % _stats.highest_damage_hit)
	_add_line("Deaths: %d" % _stats.deaths)
	_add_line("Playtime: %s" % format_playtime(_stats.playtime_seconds))
	_add_damage_chart()
	if _achievements == null:
		return
	_add_line("Achievements (%d of %d)" % [_achievements.unlocked.size(), _achievements.definitions.size()], "HeadingLabel")
	for definition: Achievement in _achievements.definitions:
		var status: String = "Unlocked" if _achievements.is_unlocked(definition.achievement_id) else "Locked"
		_add_line("[%s] %s: %s" % [status, definition.display_name, definition.description], "" if status == "Unlocked" else "MutedLabel")


## Damage dealt against damage received, two thin bars on one shared scale. Each bar is named and carries its
## value as text, and the same numbers are in the lines above, so colour is never the only channel.
func _add_damage_chart() -> void:
	var peak: float = maxf(float(maxi(_stats.damage_dealt, _stats.damage_received)), 1.0)
	var chart: VBoxContainer = VBoxContainer.new()
	chart.add_theme_constant_override("separation", UITheme.spacing("xs"))
	_content.add_child(chart)
	_extras.append(chart)
	var title: Label = Label.new()
	title.text = "Damage dealt and received"
	title.theme_type_variation = "HeadingLabel"
	chart.add_child(title)
	_add_chart_row(chart, 1, "Dealt", _stats.damage_dealt, peak, "ChartBar")
	_add_chart_row(chart, 2, "Received", _stats.damage_received, peak, "ChartBar2")


func _add_chart_row(chart: VBoxContainer, series: int, name_text: String, value: int, peak: float, bar_variation: String) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", UITheme.spacing("md"))
	chart.add_child(row)
	row.add_child(UIGlyph.make(UIGlyph.Shape.SQUARE, "series_%d" % series, 10))
	var name_label: Label = Label.new()
	name_label.text = name_text
	name_label.theme_type_variation = "MutedLabel"
	name_label.custom_minimum_size = Vector2(72.0, 0.0)
	row.add_child(name_label)
	var bar: ProgressBar = ProgressBar.new()
	bar.theme_type_variation = bar_variation
	bar.show_percentage = false
	bar.max_value = peak
	bar.value = float(value)
	bar.custom_minimum_size = Vector2(0.0, 6.0)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(bar)
	var value_label: Label = Label.new()
	value_label.text = str(value)
	value_label.custom_minimum_size = Vector2(80.0, 0.0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)


## Text of every label currently on the screen, in order.
func get_label_texts() -> Array[String]:
	var texts: Array[String] = []
	for label: Label in _labels:
		texts.append(label.text)
	return texts


## Formats seconds as H:MM:SS.
static func format_playtime(seconds: float) -> String:
	var total: int = int(maxf(seconds, 0.0))
	return "%d:%02d:%02d" % [total / 3600, (total / 60) % 60, total % 60]


func _add_line(text: String, variation: String = "") -> void:
	var label: Label = Label.new()
	label.text = text
	if variation != "":
		label.theme_type_variation = variation
	_content.add_child(label)
	_labels.append(label)
