#include "tlw/big_num.hpp"

#include <algorithm>
#include <cerrno>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <limits>

namespace tlw {

namespace {

const char* const kSuffixes[] = {"K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No"};

std::string format(const char* pattern, double value) {
    char buffer[64];
    std::snprintf(buffer, sizeof buffer, pattern, value);
    return buffer;
}

}  // namespace

bool is_equal_approx(double a, double b) {
    if (a == b) return true;
    double tolerance = 1e-5 * std::fabs(a);
    if (tolerance < 1e-5) tolerance = 1e-5;
    return std::fabs(a - b) < tolerance;
}

BigNum BigNum::from_int(std::int64_t value) {
    return from_double(static_cast<double>(value));
}

BigNum BigNum::from_double(double value) {
    BigNum result;
    if (std::isnan(value) || std::isinf(value) || value <= 0.0) return result;
    result.set_normalised(value, 0);
    return result;
}

BigNum BigNum::from_save(const std::string& mantissa_text, double exponent) {
    BigNum result;
    if (mantissa_text.empty()) return result;
    char* end = nullptr;
    errno = 0;
    const double m = std::strtod(mantissa_text.c_str(), &end);
    if (end == mantissa_text.c_str() || *end != '\0') return result;
    if (std::isnan(m) || std::isinf(m) || std::isnan(exponent) || std::isinf(exponent)) return result;
    if (m <= 0.0 || !is_equal_approx(exponent, std::floor(exponent))) return result;
    const double clamped = std::clamp(exponent, static_cast<double>(kMinExponent),
                                      static_cast<double>(kMaxExponent));
    result.set_normalised(m, static_cast<std::int64_t>(clamped));
    return result;
}

BigNum BigNum::add(const BigNum& other) const {
    if (other.is_zero()) return *this;
    if (is_zero()) return other;
    const bool self_is_big = exponent_ >= other.exponent_;
    const BigNum& big = self_is_big ? *this : other;
    const BigNum& small = self_is_big ? other : *this;
    const std::int64_t gap = big.exponent_ - small.exponent_;
    if (gap > kAlignCutoff) return big;
    BigNum result;
    const double aligned = big.mantissa_ + small.mantissa_ * std::pow(10.0, -static_cast<double>(gap));
    result.set_normalised(aligned, big.exponent_);
    return result;
}

BigNum BigNum::multiply(const BigNum& other) const {
    BigNum result;
    if (is_zero() || other.is_zero()) return result;
    result.set_normalised(mantissa_ * other.mantissa_, exponent_ + other.exponent_);
    return result;
}

int BigNum::compare(const BigNum& other) const {
    if (is_zero() && other.is_zero()) return 0;
    if (is_zero()) return -1;
    if (other.is_zero()) return 1;
    if (exponent_ != other.exponent_) return exponent_ > other.exponent_ ? 1 : -1;
    if (mantissa_ == other.mantissa_) return 0;
    return mantissa_ > other.mantissa_ ? 1 : -1;
}

double BigNum::to_double() const {
    if (is_zero()) return 0.0;
    if (exponent_ > 308) return std::numeric_limits<double>::infinity();
    return mantissa_ * std::pow(10.0, static_cast<double>(exponent_));
}

std::string BigNum::mantissa_text() const {
    return format("%.17g", mantissa_);
}

std::string BigNum::to_display_string() const {
    if (is_zero()) return "0";
    if (exponent_ >= 0 && exponent_ < 3) {
        const double value = mantissa_ * std::pow(10.0, static_cast<double>(exponent_));
        if (is_equal_approx(value, std::floor(value))) {
            return std::to_string(static_cast<long long>(value));
        }
        return format("%.2f", value);
    }
    if (exponent_ >= 3 && exponent_ <= 30) {
        const std::int64_t tier = exponent_ / 3;
        const double scaled = mantissa_ * std::pow(10.0, static_cast<double>(exponent_ - tier * 3));
        return format("%.2f", scaled) + kSuffixes[tier - 1];
    }
    return scientific();
}

std::string BigNum::scientific() const {
    std::string digits = format("%.2f", mantissa_);
    std::int64_t shown = exponent_;
    if (digits == "10.00") {
        digits = "1.00";
        shown += 1;
    }
    if (digits.find('.') != std::string::npos) {
        digits.erase(digits.find_last_not_of('0') + 1);
        if (!digits.empty() && digits.back() == '.') digits.pop_back();
    }
    return digits + "e" + std::to_string(shown);
}

void BigNum::set_normalised(double m, std::int64_t e) {
    if (std::isnan(m) || std::isinf(m) || m <= 0.0) {
        mantissa_ = 0.0;
        exponent_ = 0;
        return;
    }
    std::int64_t shift = static_cast<std::int64_t>(std::floor(std::log(m) / std::log(10.0)));
    double scaled = m;
    if (shift > 0) {
        scaled = m / std::pow(10.0, static_cast<double>(shift));
    } else if (shift < 0) {
        // Two steps keep denormal inputs finite.
        scaled = m * std::pow(10.0, static_cast<double>(-shift - 150)) * std::pow(10.0, 150.0);
    }
    while (scaled >= 10.0) {
        scaled /= 10.0;
        shift += 1;
    }
    while (scaled < 1.0) {
        scaled *= 10.0;
        shift -= 1;
    }
    // pow() rounding can leave 9.9999999999999x; snap that to the next power of ten.
    if (scaled > 10.0 - kSnapEpsilon) {
        scaled = 1.0;
        shift += 1;
    }
    mantissa_ = scaled;
    exponent_ = std::clamp(e + shift, kMinExponent, kMaxExponent);
}

}  // namespace tlw
