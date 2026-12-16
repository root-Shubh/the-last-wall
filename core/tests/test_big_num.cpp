// Ported from game/tests/test_big_num.gd (SVTLW-109): the same cases and expected text.
#include <cmath>
#include <limits>
#include <string>

#include "check.hpp"
#include "tlw/big_num.hpp"

using tlw::BigNum;

static bool same(const BigNum& a, const BigNum& b) {
    return a.mantissa() == b.mantissa() && a.exponent() == b.exponent();
}

static void test_display() {
    std::puts("display");
    CHECK(BigNum::from_int(0).to_display_string() == "0", "zero shows 0");
    CHECK(BigNum::from_int(999).to_display_string() == "999", "999 shows as an integer");
    CHECK(BigNum::from_int(1000).to_display_string() == "1.00K", "1000 shows 1.00K");
    CHECK(BigNum::from_int(1000000).to_display_string() == "1.00M", "1e6 shows 1.00M");
    CHECK(BigNum::from_int(1500000000000).to_display_string() == "1.50T", "1.5e12 shows 1.50T");
    CHECK(BigNum::from_double(1.0e20).to_display_string() == "100.00Qi", "1e20 shows 100.00Qi");
    CHECK(BigNum::from_double(1.5e33).to_display_string() == "1.5e33", "1.5e33 uses scientific notation");
    CHECK(BigNum::from_double(1.0e-5).to_display_string() == "1e-5", "small fractions use scientific notation");
    CHECK(BigNum::from_int(-5).is_zero(), "negative input becomes zero");
    CHECK(BigNum::from_double(std::nan("")).is_zero() &&
              BigNum::from_double(std::numeric_limits<double>::infinity()).is_zero(),
          "NaN and inf become zero");
}

static void test_arithmetic() {
    std::puts("arithmetic");
    const BigNum sum = BigNum::from_int(1000).add(BigNum::from_double(2.5e7));
    CHECK(sum.to_display_string() == "25.00M", "1e3 + 2.5e7 shows 25.00M (mixed exponents)");
    const BigNum tiny = BigNum::from_double(1.0e40);
    CHECK(same(tiny.add(BigNum::from_int(1)), tiny), "adding 1 to 1e40 keeps the exact value");
    CHECK(BigNum::from_int(1000).multiply(BigNum::from_int(1000)).to_display_string() == "1.00M",
          "1e3 * 1e3 is 1e6");
    const BigNum product = BigNum::from_int(2000).multiply(BigNum::from_double(3.0e30));
    CHECK(product.to_display_string() == "6e33", "2e3 * 3e30 is 6e33");
    CHECK(BigNum::from_int(0).add(BigNum::from_int(7)).to_display_string() == "7", "zero plus 7 is 7");
    CHECK(BigNum::from_int(7).multiply(BigNum::from_int(0)).is_zero(), "anything times zero is zero");
}

static void test_compare() {
    std::puts("compare");
    CHECK(BigNum::from_int(999).compare(BigNum::from_int(1000)) == -1, "999 is less than 1000");
    CHECK(BigNum::from_int(5).compare(BigNum::from_int(5)) == 0, "equal values compare 0");
    CHECK(BigNum::from_double(1.5e33).is_greater_than(BigNum::from_double(9.0e32)),
          "1.5e33 is greater than 9e32");
    CHECK(BigNum::from_double(2.0e10).is_greater_than(BigNum::from_int(3)),
          "larger exponent wins over mantissa");
    CHECK(BigNum::from_int(0).compare(BigNum::from_int(1)) == -1, "zero is below positive values");
    CHECK(!BigNum().is_greater_than(BigNum()), "zero is not greater than zero");
}

static void test_save() {
    std::puts("save");
    const BigNum original = BigNum::from_double(1.2345678901234567e37);
    const BigNum restored = BigNum::from_save(original.mantissa_text(), static_cast<double>(original.exponent()));
    CHECK(same(restored, original), "text round trip keeps mantissa and exponent");
    const double inf = std::numeric_limits<double>::infinity();
    CHECK(BigNum::from_save("1.5", 2.5).is_zero(), "non-integer exponent loads as zero");
    CHECK(BigNum::from_save("nan", 3).is_zero(), "NaN mantissa loads as zero");
    CHECK(BigNum::from_save("2.0", inf).is_zero(), "infinite exponent loads as zero");
    CHECK(BigNum::from_save("-2.0", 3).is_zero(), "negative mantissa loads as zero");
    CHECK(BigNum::from_save("", 3).is_zero(), "missing mantissa loads as zero");
    CHECK(BigNum::from_save("abc", 3).is_zero(), "non-numeric text mantissa loads as zero");
    CHECK(BigNum::from_save("2.0", std::nan("")).is_zero(), "NaN exponent loads as zero");
    CHECK(BigNum::from_save("2.0abc", 3).is_zero(), "trailing junk in the mantissa loads as zero");
    const BigNum clamped = BigNum::from_save("1.0", 1.0e300);
    CHECK(clamped.exponent() == BigNum::kMaxExponent, "huge exponent is clamped to the maximum");
}

static void test_no_nan() {
    std::puts("no NaN");
    BigNum value = BigNum::from_double(7.7);
    bool bad = false;
    for (int i = 0; i < 300; ++i) {
        value = value.multiply(BigNum::from_double(9.9)).add(BigNum::from_double(1.0e-300));
        if (std::isnan(value.mantissa()) || std::isinf(value.mantissa()) ||
            value.to_display_string().find("nan") != std::string::npos) {
            bad = true;
        }
    }
    CHECK(!bad, "300 multiplications and additions stay finite");
    CHECK(value.mantissa() >= 1.0 && value.mantissa() < 10.0, "mantissa stays normalised");
    volatile double a = 1.0e-300;
    const double subnormal = a * 1.0e-20;
    const BigNum denormal = BigNum::from_double(subnormal);
    CHECK(!denormal.is_zero() && !std::isnan(denormal.mantissa()) && denormal.exponent() < -300,
          "denormal input stays finite");
    const BigNum huge = BigNum::from_double(1.0e308).multiply(BigNum::from_double(1.0e308));
    CHECK(huge.exponent() == 616 && tlw::is_equal_approx(huge.mantissa(), 1.0),
          "1e308 * 1e308 is 1e616, no float overflow");
    CHECK(BigNum::from_double(1.0e308).to_double() > 0.0, "to_double of a large value is positive");
}

int main() {
    test_display();
    test_arithmetic();
    test_compare();
    test_save();
    test_no_nan();
    return finish();
}
