#include "tlw/godot_random.hpp"

#include <cmath>

namespace tlw {

GodotRandom::GodotRandom(std::uint64_t seed, std::uint64_t stream) : inc_((stream << 1u) | 1u) {
    randi();
    state_ += seed;
    randi();
}

std::uint32_t GodotRandom::randi() {
    const std::uint64_t old = state_;
    state_ = old * 6364136223846793005ULL + inc_;
    const auto shifted = static_cast<std::uint32_t>(((old >> 18u) ^ old) >> 27u);
    const auto rot = static_cast<std::uint32_t>(old >> 59u);
    return (shifted >> rot) | (shifted << ((32u - rot) & 31u));
}

std::uint32_t GodotRandom::bounded(std::uint32_t bound) {
    const std::uint32_t threshold = (0u - bound) % bound;
    for (;;) {
        const std::uint32_t r = randi();
        if (r >= threshold) {
            return r % bound;
        }
    }
}

std::int32_t GodotRandom::randi_range(std::int32_t from, std::int32_t to) {
    if (from == to) {
        return from;
    }
    const std::int64_t low = from < to ? from : to;
    const std::int64_t high = from < to ? to : from;
    const auto span = static_cast<std::uint32_t>(high - low);
    const std::uint32_t roll = span == UINT32_MAX ? randi() : bounded(span + 1u);
    return static_cast<std::int32_t>(static_cast<std::int64_t>(roll) + low);
}

float GodotRandom::randf() {
    const std::uint32_t lead = randi();
    if (lead == 0) {
        return 0.0f;
    }
    int zeros = 0;
    for (std::uint32_t bit = 0x80000000u; (lead & bit) == 0; bit >>= 1u) {
        ++zeros;
    }
    return std::ldexp(static_cast<float>(randi() | 0x80000001u), -32 - zeros);
}

std::uint32_t godot_hash(const std::string& text) {
    std::uint32_t hash = 5381;
    for (const char c : text) {
        hash = hash * 33u + static_cast<unsigned char>(c);
    }
    return hash;
}

}  // namespace tlw
