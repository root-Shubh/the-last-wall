// Central damage pipeline. C++ port of game/systems/damage_calculator.gd (SVTLW-109).
// Order: base x upgrade multiplier x critical, then armour (floored at zero), then resistance.
#pragma once

namespace tlw {

enum class DamageType { Physical, Fire, Ice, Lightning, Poison, Holy };

/// `resistance` is the share of damage kept: 0 means fully resisted, 1 means none, and
/// above 1 means vulnerable (1.5 takes 50 percent more). `roll` is in [0, 1).
double calculate_damage(double base_damage, double upgrade_multiplier, double crit_chance,
                        double crit_multiplier, double armour, double resistance, double roll);

/// True when a roll in [0, 1) lands a critical hit for the given chance.
bool is_critical(double crit_chance, double roll);

}  // namespace tlw
