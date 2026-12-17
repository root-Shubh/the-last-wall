## Checks that the Godot rules give the same numbers as the C++ port in core/ (SVTLW-109).
## Run: godot --headless --path game -s res://tests/test_core_parity.gd
extends SceneTree

const TABLE: String = "res://../core/tests/fixtures/economy_parity.csv"
const EXPECTED_ROWS: int = 1352

var _failures: int = 0


func _initialize() -> void:
	var generator: WaveGenerator = WaveGenerator.new()
	generator.stage_table = load("res://resources/waves/wave_stages.tres")
	var upgrades: UpgradeManager = UpgradeManager.new()
	for id: String in ["archer_attack_speed", "archer_damage", "gold_per_kill", "repair_rate", "wall_max_health"]:
		upgrades.definitions.append(load("res://resources/upgrades/%s.tres" % id))
	var production: ProductionManager = ProductionManager.new()
	for id: String in ["iron_mine", "lumber_mill", "quarry"]:
		production.definitions.append(load("res://resources/buildings/%s.tres" % id))
	var state: FakeState = FakeState.new()
	production.state = state

	var file: FileAccess = FileAccess.open(ProjectSettings.globalize_path("res://").path_join("../core/tests/fixtures/economy_parity.csv"), FileAccess.READ)
	_check(file != null, "parity table opens (%s)" % TABLE)
	var rows: int = 0
	var wrong: int = 0
	while file != null and not file.eof_reached():
		var line: String = file.get_line().strip_edges()
		if line.is_empty() or line.begins_with("#"):
			continue
		rows += 1
		var actual: String = _recompute(line.split(","), generator, upgrades, production, state)
		if actual != line:
			wrong += 1
			if wrong <= 5:
				print("  table %s, Godot %s" % [line, actual])
	_check(rows == EXPECTED_ROWS, "read %d of %d rows" % [rows, EXPECTED_ROWS])
	_check(wrong == 0, "Godot gives every row of the parity table (%d differ)" % wrong)

	upgrades.free()
	production.free()
	state.free()
	print("RESULT: %s (%d failure(s))" % ["PASS" if _failures == 0 else "FAIL", _failures])
	quit(0 if _failures == 0 else 1)


func _recompute(cells: PackedStringArray, generator: WaveGenerator, upgrades: UpgradeManager, production: ProductionManager, state: FakeState) -> String:
	var kind: String = cells[0]
	var key: String = cells[1]
	var index: int = int(cells[2])
	var row: String = "%s,%s,%s," % [kind, key, cells[2]]
	match kind:
		"wave":
			var wave: WaveDefinition = generator.generate(index)
			return row + "%s,%d,%d" % [wave.enemy_type_id, wave.enemy_count, wave.spawn_interval_ticks]
		"cost":
			upgrades.levels[key] = index
			return row + str(upgrades.cost_for(key))
		"output":
			state.production_levels[key] = index
			return row + str(production.output_per_interval(key))
		"exposed":
			var chance: float = production.definition(key).exposure_chance_per_interval
			return row + ("1" if production._is_exposed(key, index, chance) else "0")
	return "unknown row kind " + kind


func _check(condition: bool, label: String) -> void:
	if condition:
		print("  ok   - %s" % label)
	else:
		_failures += 1
		print("  FAIL - %s" % label)


class FakeState extends Node:
	var production_levels: Dictionary = {}
