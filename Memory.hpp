#pragma once
#include <stdint.h>
#include <string>
#include <vector>

namespace Mem {
    uintptr_t base();
    bool      ok(uintptr_t a);
    template<typename T> T read(uintptr_t a);
    template<typename T> void write(uintptr_t a, T v);
    std::vector<uintptr_t> scan(uintptr_t r, size_t len, const std::string& pat);
    std::string str(uintptr_t a);
}
