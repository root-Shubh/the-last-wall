// Ported from game/tests/test_damage_calculator.gd (SVTLW-109).
#include <cmath>

#include "check.hpp"
#include "tlw/damage.hpp"

using tlw::calculate_damage;
using tlw::is_critical;

static bool approx(double a, double b) { return std::fabs(a - b) < 0.0001; }

int main() {
    std::puts("plain hit");
    CHECK(approx(calculate_damage(10.0, 1.0, 0.0, 2.0, 0.0, 1.0, 0.99), 10.0),
          "no modifiers returns base damage");

    std::puts("upgrades and crit");
    CHECK(approx(calculate_damage(10.0, 1.5, 0.0, 2.0, 0.0, 1.0, 0.99), 15.0),
          "upgrade multiplier scales base damage");
    CHECK(approx(calculate_damage(10.0, 1.0, 0.5, 2.0, 0.0, 1.0, 0.2), 20.0),
          "roll under crit chance applies crit multiplier");
    CHECK(approx(calculate_damage(10.0, 1.0, 0.5, 2.0, 0.0, 1.0, 0.8), 10.0),
          "roll over crit chance does not crit");

    std::puts("armour");
    CHECK(approx(calculate_damage(10.0, 1.0, 0.0, 2.0, 4.0, 1.0, 0.99), 6.0),
          "armour subtracts flat damage");
    CHECK(approx(calculate_damage(3.0, 1.0, 0.0, 2.0, 50.0, 1.0, 0.99), 0.0),
          "armour cannot make damage negative");

    std::puts("resistance");
    CHECK(approx(calculate_damage(10.0, 1.0, 0.0, 2.0, 0.0, 0.0, 0.99), 0.0),
          "zero resistance blocks all damage");
    CHECK(approx(calculate_damage(10.0, 1.0, 0.0, 2.0, 0.0, 1.5, 0.99), 15.0),
          "vulnerability above 1.0 increases damage");
    CHECK(approx(calculate_damage(10.0, 1.0, 0.0, 2.0, 4.0, 0.5, 0.99), 3.0),
          "armour applies before resistance");

    std::puts("crit roll");
    CHECK(is_critical(1.0, 0.999), "100 percent chance always crits");
    CHECK(!is_critical(0.0, 0.0), "0 percent chance never crits");
    CHECK(is_critical(0.25, 0.1) && !is_critical(0.25, 0.3), "crit threshold is the chance");
    return finish();
}
