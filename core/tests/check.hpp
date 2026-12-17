// A tiny test helper so the core library needs no outside test framework.
#pragma once

#include <cstdio>

inline int g_failures = 0;

#define CHECK(condition, label)                                  \
    do {                                                         \
        if (condition) {                                         \
            std::printf("  ok   - %s\n", label);                 \
        } else {                                                 \
            ++g_failures;                                        \
            std::printf("  FAIL - %s\n", label);                 \
        }                                                        \
    } while (0)

inline int finish() {
    std::printf("RESULT: %s (%d failure(s))\n", g_failures == 0 ? "PASS" : "FAIL", g_failures);
    return g_failures == 0 ? 0 : 1;
}
