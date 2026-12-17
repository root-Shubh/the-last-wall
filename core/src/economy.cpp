#include "tlw/economy.hpp"

#include <algorithm>
#include <cmath>
#include <cstddef>

#include "tlw/godot_random.hpp"

namespace tlw {
namespace {

constexpr double kLevelMultiplier = 1.5;

std::string pick_enemy(const WaveStage& stage, int wave_number) {
    if (stage.enemy_ids.empty()) {
        return "undead_infantry";
    }
    int total = 0;
    for (const int weight : stage.enemy_weights) {
        total += std::max(weight, 0);
    }
    if (total <= 0) {
        return stage.enemy_ids.front();
    }
    GodotRandom rng(static_cast<std::uint64_t>(wave_number));
    int roll = rng.randi_range(0, total - 1);
    for (std::size_t i = 0; i < stage.enemy_ids.size(); ++i) {
        roll -= std::max(stage.enemy_weights[i], 0);
        if (roll < 0) {
            return stage.enemy_ids[i];
        }
    }
    return stage.enemy_ids.front();
}

}  // namespace

std::optional<Wave> generate_wave(const std::vector<WaveStage>& stages, int wave_number) {
    for (const WaveStage& stage : stages) {
        if (wave_number < stage.first_wave || wave_number > stage.last_wave) {
            continue;
        }
        const int progress = wave_number - stage.first_wave;
        Wave wave;
        wave.number = wave_number;
        wave.enemy_type_id = pick_enemy(stage, wave_number);
        wave.enemy_count = std::max(
            1, stage.base_count + static_cast<int>(std::floor(progress * stage.count_growth)));
        wave.spawn_interval_ticks = std::max(
            stage.min_interval_ticks,
            stage.base_interval_ticks - static_cast<int>(std::floor(progress * stage.interval_decrease)));
        return wave;
    }
    return std::nullopt;
}

std::int64_t upgrade_cost(int base_cost, double cost_multiplier, int level) {
    return static_cast<std::int64_t>(std::floor(base_cost * std::pow(cost_multiplier, level)));
}

int production_output(int per_interval, int level) {
    if (level < 1) {
        return 0;
    }
    return static_cast<int>(std::floor(per_interval * std::pow(kLevelMultiplier, level - 1)));
}

bool is_exposed(const std::string& building_id, std::int64_t interval_index, double chance) {
    if (chance <= 0.0) {
        return false;
    }
    GodotRandom rng(godot_hash(building_id + ":" + std::to_string(interval_index)));
    return static_cast<double>(rng.randf()) < chance;
}

}  // namespace tlw
