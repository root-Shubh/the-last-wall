# core

The portable rules library for The Last Wall (SVTLW-109). Plain C++17, no engine
dependencies. It is the first step of the Unreal Engine migration (epic SVTLW-106):
the rules are ported here, proven identical to the Godot behaviour by the same test
cases, and then wrapped by an Unreal module (SVTLW-108).

## Contents

- `include/tlw/big_num.hpp`: `BigNum`, port of `game/systems/big_num.gd`.
- `include/tlw/damage.hpp`: damage pipeline, port of `game/systems/damage_calculator.gd`.
- `include/tlw/economy.hpp`: wave generation, upgrade costs and building output, ports of
  `wave_generator.gd`, `upgrade_manager.gd` and `production_manager.gd` (calculations only).
- `include/tlw/godot_random.hpp`: Godot's random generator and string hash, so seeded picks match.
- `tests/`: ported Godot test cases, plus `fixtures/economy_parity.csv`, which both the C++ test
  and `game/tests/test_core_parity.gd` must reproduce. Regenerate it with `make_parity_table.cpp`.

## Build and test

```sh
cmake -S core -B core/build -DCMAKE_BUILD_TYPE=Release
cmake --build core/build
ctest --test-dir core/build --output-on-failure
```

## Rules for adding code here

- No Unreal, Godot or other engine headers. Standard library only.
- Every Godot system moved here keeps its Godot test cases, ported, in `tests/`.
- Save data is text and numbers only, so both engines can read the same save.

## Not ported yet

Purchasing and production state, wave running, the Horde Director, balance simulator and the save container.
They follow the same pattern and are tracked under SVTLW-109 and SVTLW-110.
