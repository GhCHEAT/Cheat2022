#include "Features.hpp"
#include "Memory.hpp"
#include <thread>
#include <unistd.h>
#import <UIKit/UIKit.h>

Settings g_set;
KEnt g_ents[64];
std::atomic<int> g_entCount{0};
static std::thread th;

// ===== OFFSETS — AJUSTA A TU BUILD =====
static const uintptr_t O_GAME = 0x4A3C9F0;
static const uintptr_t O_LOCAL= 0x5A0;
static const uintptr_t O_LIST = 0x2B8;
static const uintptr_t O_CNT  = 0x2C0;
static const uintptr_t O_POS  = 0x134;
static const uintptr_t O_HP   = 0x210;
static const uintptr_t O_TEAM = 0x2E4;
static const uintptr_t O_DIST = 0x1A0;
static const uintptr_t O_CAM  = 0x6C0;
static const uintptr_t O_FOV  = 0x6E4;
static const uintptr_t O_FLAGS= 0x710;
static const uintptr_t O_DELAY= 0x718;
// ======================================

static uintptr_t G() { return Mem::read<uintptr_t>(Mem::base() + O_GAME); }

static bool w2s(const float* m, float x, float y, float z, float sw, float sh, float* ox, float* oy) {
    float cx = m[0]*x + m[4]*y + m[8]*z  + m[12];
    float cy = m[1]*x + m[5]*y + m[9]*z  + m[13];
    float cw = m[3]*x + m[7]*y + m[11]*z + m[15];
    if (cw < 0.01f) return false;
    *ox = (cx / cw * 0.5f + 0.5f) * sw;
    *oy = (1.f - (cy / cw * 0.5f + 0.5f)) * sh;
    return true;
}

void Feat::apply() {
    uintptr_t g = G(); if (!g) return;
    Mem::write<float>(g + O_FOV, g_set.fov.load());
    Mem::write<float>(g + O_DELAY, g_set.delay.load());
    uint32_t f = 0;
    if (g_set.aimbot) f |= 1;
    if (g_set.silent) f |= 2;
    if (g_set.visibleCheck) f |= 4;
    if (g_set.trigger) f |= 8;
    if (g_set.targetPeds) f |= 16;
    if (g_set.targetDead) f |= 32;
    Mem::write<uint32_t>(g + O_FLAGS, f);
}

static void render() {
    int n = 0;
    uintptr_t g = G(); if (!g) { g_entCount = 0; return; }
    uintptr_t local = Mem::read<uintptr_t>(g + O_LOCAL);
    uintptr_t list  = Mem::read<uintptr_t>(g + O_LIST);
    int cnt = Mem::read<int>(g + O_CNT);
    float cam[16]; if (!Mem::ok(g + O_CAM)) { g_entCount = 0; return; }
    memcpy(cam, (void*)(g + O_CAM), sizeof(cam));
    CGRect sc = [[UIScreen mainScreen] bounds];
    int myTeam = Mem::read<int>(local + O_TEAM);
    for (int i = 0; i < cnt && n < 64; ++i) {
        uintptr_t e = Mem::read<uintptr_t>(list + i * 8);
        if (!e || e == local) continue;
        if (Mem::read<int>(e + O_TEAM) == myTeam) continue;
        float d = Mem::read<float>(e + O_DIST);
        if (d > g_set.espRange) continue;
        float px = Mem::read<float>(e + O_POS);
        float py = Mem::read<float>(e + O_POS + 4);
        float pz = Mem::read<float>(e + O_POS + 8);
        float sx, sy, hx, hy;
        if (!w2s(cam, px, py, pz, sc.size.width, sc.size.height, &sx, &sy)) continue;
        if (!w2s(cam, px, py + 1.75f, sc.size.width, sc.size.height, &hx, &hy)) continue;
        float h = fabsf(sy - hy); if (h < 6) continue;
        g_ents[n++] = { sx, sy, h * 0.42f, h, d, Mem::read<int>(e + O_HP), true };
    }
    g_entCount = n;
}

static void loop() {
    while (g_set.running) { apply(); render(); usleep(16000); }
}
void Feat::start() { g_set.running = true; th = std::thread(loop); }
void Feat::stop()  { g_set.running = false; if (th.joinable()) th.join(); }
