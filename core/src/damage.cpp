#include "tlw/damage.hpp"

#include <algorithm>

namespace tlw {

double calculate_damage(double base_damage, double upgrade_multiplier, double crit_chance,
                        double crit_multiplier, double armour, double resistance, double roll) {
    double damage = base_damage * std::max(upgrade_multiplier, 0.0);
    if (is_critical(crit_chance, roll)) damage *= std::max(crit_multiplier, 1.0);
    damage = std::max(damage - std::max(armour, 0.0), 0.0);
    damage *= std::max(resistance, 0.0);
    return damage;
}

bool is_critical(double crit_chance, double roll) {
    return roll < std::clamp(crit_chance, 0.0, 1.0);
}

}  // namespace tlw
