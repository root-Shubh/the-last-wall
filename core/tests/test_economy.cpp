#include <cstddef>
#include <fstream>
#include <sstream>
#include <string>
#include <vector>

#include "check.hpp"
#include "economy_data.hpp"
#include "tlw/godot_random.hpp"

namespace {

std::vector<std::string> split(const std::string& line) {
    std::vector<std::string> cells;
    std::stringstream stream(line);
    for (std::string cell; std::getline(stream, cell, ',');) {
        cells.push_back(cell);
    }
    return cells;
}

// Recomputes one table row from the C++ rules and returns it in the table's format.
std::string recompute(const std::vector<std::string>& cells) {
    const std::string& kind = cells[0];
    const std::string& key = cells[1];
    const int index = std::stoi(cells[2]);
    std::string row = kind + ',' + key + ',' + cells[2] + ',';
    if (kind == "wave") {
        const auto w = tlw::generate_wave(wave_stages(), index);
        return row + w->enemy_type_id + ',' + std::to_string(w->enemy_count) + ',' +
               std::to_string(w->spawn_interval_ticks);
    }
    if (kind == "cost") {
        const Upgrade& u = kUpgrades.at(key);
        return row + std::to_string(tlw::upgrade_cost(u.base_cost, u.multiplier, index));
    }
    const Building& b = kBuildings.at(key);
    if (kind == "output") {
        return row + std::to_string(tlw::production_output(b.per_interval, index));
    }
    return row + (tlw::is_exposed(key, index, b.exposure) ? "1" : "0");
}

}  // namespace

int main() {
    // Published output of the PCG reference demo (seed 42, stream 54): independent of this code.
    tlw::GodotRandom reference(42u, 54u);
    const std::uint32_t expected[] = {0xa15c02b7u, 0x7b47f409u, 0xba1d3330u,
                                      0x83d2f293u, 0xbfa4784bu, 0xcbed606eu};
    bool matches = true;
    for (const std::uint32_t value : expected) {
        matches = reference.randi() == value && matches;
    }
    CHECK(matches, "generator matches the PCG reference output");
    CHECK(tlw::godot_hash("") == 5381u && tlw::godot_hash("a") == 177670u, "hash is djb2");

    const auto stages = wave_stages();
    CHECK(!tlw::generate_wave(stages, 0).has_value(), "wave 0 has no definition");
    CHECK(tlw::generate_wave(stages, 151).has_value(), "wave 151 is the Endless stage");
    CHECK(tlw::production_output(5, 0) == 0, "an unbuilt building produces nothing");
    CHECK(!tlw::is_exposed("quarry", 1, 0.0), "no exposure without a chance");

    std::ifstream table(TLW_PARITY_TABLE);
    CHECK(table.good(), "parity table opens");
    std::size_t rows = 0;
    std::size_t wrong = 0;
    for (std::string line; std::getline(table, line);) {
        if (!line.empty() && line.back() == '\r') {
            line.pop_back();
        }
        if (line.empty() || line[0] == '#') {
            continue;
        }
        ++rows;
        if (recompute(split(line)) != line) {
            if (++wrong <= 5) {
                std::printf("  differs: %s\n", line.c_str());
            }
        }
    }
    CHECK(rows == 1352, "every parity row was read");
    CHECK(wrong == 0, "C++ rules give every row of the parity table");
    return finish();
}
