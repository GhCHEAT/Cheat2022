#include "Memory.hpp"
#include <mach-o/dyld.h>
#include <mach/mach.h>
#include <string.h>

static uintptr_t g_b = 0;
uintptr_t Mem::base() {
    if (!g_b) g_b = _dyld_get_image_vmaddr_slide(0) + (uintptr_t)_dyld_get_image_header(0);
    return g_b;
}
bool Mem::ok(uintptr_t a) {
    if (!a) return false;
    vm_address_t r = a; vm_size_t s = 0;
    vm_region_basic_info_data_64_t i; mach_port_t o;
    mach_msg_type_number_t c = VM_REGION_BASIC_INFO_COUNT_64;
    return vm_region_64(mach_task_self(), &r, &s, VM_REGION_BASIC_INFO_64,
                        (vm_region_info_t)&i, &c, &o) == KERN_SUCCESS
           && a >= r && a < r + s;
}
template<typename T> T Mem::read(uintptr_t a) { T o{}; if (ok(a)) memcpy(&o, (void*)a, sizeof(T)); return o; }
template<typename T> void Mem::write(uintptr_t a, T v) { if (ok(a)) memcpy((void*)a, &v, sizeof(T)); }
template int32_t   Mem::read<int32_t>(uintptr_t);
template float     Mem::read<float>(uintptr_t);
template uintptr_t Mem::read<uintptr_t>(uintptr_t);
template void Mem::write<int32_t>(uintptr_t, int32_t);
template void Mem::write<float>(uintptr_t, float);
template void Mem::write<uint32_t>(uintptr_t, uint32_t);

std::vector<uintptr_t> Mem::scan(uintptr_t r, size_t len, const std::string& p) {
    std::vector<uint8_t> b, m;
    for (size_t i = 0; i < p.size();) {
        if (p[i] == ' ') { i++; continue; }
        if (p[i] == '?') { b.push_back(0); m.push_back(0); i += 2; }
        else { b.push_back(strtoul(p.substr(i,2).c_str(), 0, 16)); m.push_back(1); i += 2; }
    }
    std::vector<uintptr_t> h; auto* q = (uint8_t*)r;
    for (size_t i = 0; i + b.size() <= len; ++i) {
        bool okk = true;
        for (size_t j = 0; j < b.size(); ++j) if (m[j] && q[i+j] != b[j]) { okk = false; break; }
        if (okk) h.push_back(r + i);
    }
    return h;
}
std::string Mem::str(uintptr_t a) { std::string s; char c; while (ok(a) && (c = *(char*)a++) && s.size() < 96) s += c; return s; }
