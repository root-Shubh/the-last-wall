// Prints the parity table from the C++ rules. Godot then checks every row independently
// (game/tests/test_core_parity.gd), so a row is trusted only when both agree.
#include <iostream>

#include "economy_data.hpp"

int main() {
    const auto stages = wave_stages();
    std::cout << "# kind,key,index,values\n";
    for (int n = 1; n <= 400; ++n) {
        const auto w = tlw::generate_wave(stages, n);
        std::cout << "wave,-," << n << ',' << w->enemy_type_id << ',' << w->enemy_count << ','
                  << w->spawn_interval_ticks << '\n';
    }
    for (const int n : {1000, 9999, 100000}) {
        const auto w = tlw::generate_wave(stages, n);
        std::cout << "wave,-," << n << ',' << w->enemy_type_id << ',' << w->enemy_count << ','
                  << w->spawn_interval_ticks << '\n';
    }
    for (const auto& [id, u] : kUpgrades) {
        for (int level = 0; level < u.max_level; ++level) {
            std::cout << "cost," << id << ',' << level << ','
                      << tlw::upgrade_cost(u.base_cost, u.multiplier, level) << '\n';
        }
    }
    for (const auto& [id, b] : kBuildings) {
        for (int level = 1; level <= b.max_level; ++level) {
            std::cout << "output," << id << ',' << level << ','
                      << tlw::production_output(b.per_interval, level) << '\n';
        }
        for (int i = 1; i <= 300; ++i) {
            std::cout << "exposed," << id << ',' << i << ',' << tlw::is_exposed(id, i, b.exposure) << '\n';
        }
    }
}
