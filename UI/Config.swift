import Foundation

enum Store {
    static let url = URL(fileURLWithPath: "/var/mobile/Documents/KOverlay.json")
    static func save() {
        let d: [String: Any] = ["aimbot": g_set.aimbot.load(), "silent": g_set.silent.load(),
                                "fov": g_set.fov.load(), "smooth": g_set.smooth.load(),
                                "box": g_set.espBox.load(), "skel": g_set.espSkel.load()]
        try? JSONSerialization.data(withJSONObject: d).write(to: url)
    }
    static func load() {
        guard let d = (try? Data(contentsOf: url)).flatMap({ try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }) else { return }
        g_set.aimbot = d["aimbot"] as? Bool ?? true
        g_set.silent = d["silent"] as? Bool ?? true
        g_set.fov    = d["fov"] as? Float ?? 120
        g_set.smooth = d["smooth"] as? Float ?? 0.45
        g_set.espBox = d["box"] as? Bool ?? true
        g_set.espSkel = d["skel"] as? Bool ?? true
    }
}
