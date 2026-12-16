#pragma once
#include <atomic>

struct Settings {
    std::atomic<bool> espBox{true}, espSkel{true}, espDist{true}, espHp{true}, espName{true};
    std::atomic<bool> aimbot{true}, silent{true}, trigger{true}, magic{true};
    std::atomic<bool> targetPeds{true}, targetDead{true}, visibleCheck{true}, fovCircle{true};
    std::atomic<float> fov{120.f}, smooth{0.45f}, delay{0.06f}, espRange{250.f};
    std::atomic<int>  aimBone{0};
    std::atomic<bool> running{true};
};
extern Settings g_set;

struct KEnt { float x, y, w, h, dist; int hp; bool vis; };
extern KEnt g_ents[64];
extern std::atomic<int> g_entCount;

namespace Feat { void start(); void stop(); void apply(); }
