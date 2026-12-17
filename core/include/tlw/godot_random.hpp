// The parts of Godot 4.7 that the rules depend on: RandomNumberGenerator (PCG32) and String::hash,
// so a seed gives the same pick here as in the Godot build (SVTLW-109).
#pragma once

#include <cstdint>
#include <string>

namespace tlw {

class GodotRandom {
public:
    static constexpr std::uint64_t kDefaultStream = 1442695040888963407ULL;

    explicit GodotRandom(std::uint64_t seed, std::uint64_t stream = kDefaultStream);

    std::uint32_t randi();
    /// Inclusive range, like RandomNumberGenerator.randi_range.
    std::int32_t randi_range(std::int32_t from, std::int32_t to);
    /// Single precision, like RandomNumberGenerator.randf in a standard Godot build.
    float randf();

private:
    std::uint32_t bounded(std::uint32_t bound);

    std::uint64_t state_ = 0;
    std::uint64_t inc_ = 0;
};

/// Godot's String.hash() (djb2). ASCII input only: resource ids are ASCII.
std::uint32_t godot_hash(const std::string& text);

}  // namespace tlw
