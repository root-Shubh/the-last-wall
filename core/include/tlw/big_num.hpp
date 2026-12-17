// Safe large-number value: mantissa in [1, 10) (or 0) times 10^exponent.
// C++ port of game/systems/big_num.gd (SVTLW-109). Same rules, same display text, so the
// Unreal build and the Godot build agree on every number. No engine dependencies.
#pragma once

#include <cstdint>
#include <string>

namespace tlw {

/// Godot's is_equal_approx for floats: relative tolerance 1e-5, never tighter than 1e-5.
bool is_equal_approx(double a, double b);

class BigNum {
public:
    static constexpr std::int64_t kMaxExponent = 1000000;
    static constexpr std::int64_t kMinExponent = -1000000;
    /// Sums whose operands differ by more orders of magnitude than this keep the larger operand.
    static constexpr std::int64_t kAlignCutoff = 20;
    static constexpr double kSnapEpsilon = 1.0e-12;

    /// Zero.
    BigNum() = default;

    static BigNum from_int(std::int64_t value);
    /// Zero, negative, NaN and infinite inputs all become zero.
    static BigNum from_double(double value);
    /// Rebuilds a saved value. `mantissa_text` is the text written by mantissa_text() and
    /// `exponent` the saved exponent. Anything malformed (not a number, NaN, infinite,
    /// non-positive mantissa, non-integer exponent) loads as zero. Exponents are clamped.
    static BigNum from_save(const std::string& mantissa_text, double exponent);

    bool is_zero() const { return mantissa_ == 0.0; }
    double mantissa() const { return mantissa_; }
    std::int64_t exponent() const { return exponent_; }

    BigNum add(const BigNum& other) const;
    BigNum multiply(const BigNum& other) const;
    /// Returns -1, 0 or 1. Zero is below every positive value.
    int compare(const BigNum& other) const;
    bool is_greater_than(const BigNum& other) const { return compare(other) > 0; }

    /// Approximate value for maths only. Returns infinity beyond the double range.
    double to_double() const;

    /// The mantissa as text with all 17 significant digits, for save files.
    std::string mantissa_text() const;

    /// "0", "999", "1.00K", "25.00M", up to "100.00No", then "1.5e33".
    std::string to_display_string() const;

private:
    void set_normalised(double m, std::int64_t e);
    std::string scientific() const;

    double mantissa_ = 0.0;
    std::int64_t exponent_ = 0;
};

}  // namespace tlw
