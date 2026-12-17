// The values in game/resources that the parity table covers. If a .tres changes, the Godot
// parity test fails until the table and these values are updated together.
#pragma once

#include <map>
#include <vector>

#include "tlw/economy.hpp"

inline std::vector<tlw::WaveStage> wave_stages() {
    const std::vector<std::string> two = {"undead_infantry", "runner"};
    const std::vector<std::string> three = {"undead_infantry", "runner", "armoured_brute"};
    return {
        {1, 30, two, {10, 3}, 5, 0.4, 20, 0.1, 8},
        {31, 70, two, {6, 5}, 12, 0.3, 16, 0.05, 10},
        {71, 110, three, {4, 3, 3}, 20, 0.25, 14, 0.03, 8},
        {111, 150, three, {2, 4, 4}, 30, 0.2, 12, 0.02, 6},
        {151, 100000, three, {2, 4, 4}, 36, 0.15, 10, 0.001, 6},
    };
}

struct Upgrade { int base_cost; double multiplier; int max_level; };
inline const std::map<std::string, Upgrade> kUpgrades = {
    {"archer_attack_speed", {30, 1.6, 5}}, {"archer_damage", {20, 1.5, 10}},
    {"gold_per_kill", {30, 1.5, 10}},      {"repair_rate", {40, 1.5, 5}},
    {"wall_max_health", {25, 1.4, 10}},
};

struct Building { int per_interval; int max_level; double exposure; };
inline const std::map<std::string, Building> kBuildings = {
    {"iron_mine", {5, 3, 0.3}}, {"lumber_mill", {4, 3, 0.1}}, {"quarry", {2, 3, 0.0}},
};
