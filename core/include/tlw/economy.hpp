// Wave generation, upgrade costs and building output, ported from wave_generator.gd,
// upgrade_manager.gd and production_manager.gd (SVTLW-109). Pure rules: the engine owns the data.
#pragma once

#include <cstdint>
#include <optional>
#include <string>
#include <vector>

namespace tlw {

struct WaveStage {
    int first_wave = 1;
    int last_wave = 1;
    std::vector<std::string> enemy_ids;
    std::vector<int> enemy_weights;  // same length as enemy_ids
    int base_count = 5;
    double count_growth = 0.0;
    int base_interval_ticks = 20;
    double interval_decrease = 0.0;
    int min_interval_ticks = 8;
};

struct Wave {
    int number = 0;
    std::string enemy_type_id;
    int enemy_count = 0;
    int spawn_interval_ticks = 0;
};

/// Empty when no stage covers the wave.
std::optional<Wave> generate_wave(const std::vector<WaveStage>& stages, int wave_number);

/// Gold cost of the next level. `level` is the number of levels already owned.
std::int64_t upgrade_cost(int base_cost, double cost_multiplier, int level);

/// Output of one production interval at `level`, before exposure. Level 0 means not built.
int production_output(int per_interval, int level);

/// Whether exposure takes one unit from this building's interval. Same inputs, same answer.
bool is_exposed(const std::string& building_id, std::int64_t interval_index, double chance);

}  // namespace tlw
