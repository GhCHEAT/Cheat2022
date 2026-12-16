import SwiftUI

enum Tab: String, CaseIterable { case aim = "Aimbot", players = "Players", world = "World",
                                 misc = "Miscellaneous", configs = "Configs" }

struct OverlayRoot: View {
    @State private var open = true
    @State private var tab: Tab = .aim
    @State private var aimbot = true, silent = true, trigger = true, magic = true
    @State private var pedals = true, dead = true, vis = true, circle = true
    @State private var fov: Double = 120, smooth: Double = 0.45, delay: Double = 0.06

    var body: some View {
        ZStack(alignment: .topLeading) {
            ESPCanvas()
            VStack(alignment: .leading, spacing: 0) {
                SpinningK { withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { open.toggle() } }
                    .padding(.leading, 14).padding(.top, 84)
                if open { panel.padding(14) }
            }
        }
        .ignoresSafeArea()
        .onAppear { Store.load() }
        .onChange(of: aimbot) { g_set.aimbot = $0 }
        .onChange(of: silent) { g_set.silent = $0 }
        .onChange(of: trigger) { g_set.trigger = $0 }
        .onChange(of: pedals) { g_set.targetPeds = $0 }
        .onChange(of: dead) { g_set.targetDead = $0 }
        .onChange(of: vis) { g_set.visibleCheck = $0 }
        .onChange(of: fov) { g_set.fov = Float($0) }
        .onChange(of: smooth) { g_set.smooth = Float($0) }
        .onChange(of: delay) { g_set.delay = Float($0) }
        .onDisappear { Store.save() }
    }

    var panel: some View {
        HStack(spacing: 0) {
            sidebar.frame(width: 148)
            Rectangle().fill(T.stroke).frame(width: 1)
            content.frame(width: 460).padding(14)
        }
        .frame(height: 420)
        .glass(radius: 26)
        .transition(.scale(scale: 0.92, anchor: .topLeading).combined(with: .opacity))
    }

    var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("K").font(.system(size: 42, weight: .black, design: .rounded))
                .foregroundStyle(.white).padding(.horizontal, 18).padding(.top, 14)
            Text("K OVERLAY").font(.system(size: 9, weight: .bold)).kerning(3)
                .foregroundStyle(T.dim).padding(.horizontal, 18).padding(.bottom, 12)
            ForEach(Tab.allCases, id: \.self) { t in
                Button { tab = t } label: {
                    HStack(spacing: 9) {
                        Rectangle().fill(tab == t ? T.text : .clear).frame(width: 2, height: 16)
                        Image(systemName: icon(t)).font(.system(size: 12))
                        Text(t.rawValue).font(.system(size: 12, weight: tab == t ? .semibold : .regular))
                        Spacer()
                    }
                    .foregroundStyle(tab == t ? T.text : T.dim)
                    .padding(.vertical, 8).padding(.trailing, 10)
                    .background(tab == t ? T.card : .clear)
                }.buttonStyle(.plain)
            }
            Spacer()
            Text("K [beta]").font(.system(size: 8)).foregroundStyle(T.dim).padding(16)
        }
    }

    func icon(_ t: Tab) -> String {
        switch t { case .aim: "scope"; case .players: "person.2"; case .world: "globe"
        case .misc: "gearshape"; case .configs: "square.on.square" }
    }

    var content: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                Card(title: "Aimbot", on: $aimbot) {
                    row("Aimbot Hotkey", "Mouse 2"); check("Target Peds", $pedals)
                    check("Visible Check", $vis); slider("Field Of View", $fov, 20...400)
                    slider("Smooth", $smooth, 0.05...1); row("Hitbox", "Head")
                    toggle("Dual Aimbot", $magic); toggle("FOV Circle", $circle)
                }
                Card(title: "Silent Aim", on: $silent) {
                    check("Enable Silent Aim", $silent); row("Hotkey", "Mouse 2")
                    slider("Field Of View", $fov, 20...400); row("Hitbox", "Head")
                    toggle("FOV Circle", $circle)
                }
                Card(title: "Triggerbot", on: $trigger) {
                    row("Triggerbot Key", "Mouse 2"); check("Target Peds", $pedals)
                    check("Target Dead", $dead); slider("Delay", $delay, 0...0.3)
                }
                Card(title: "Magic Bullet", on: $magic) {
                    check("Enable Magic Bullet", $magic); row("Hotkey", "Mouse 2")
                    slider("Field Of View", $fov, 20...400); toggle("FOV Circle", $circle)
                }
            }
        }
    }

    func row(_ l: String, _ v: String) -> some View {
        HStack { Text(l).font(.system(size: 11)).foregroundStyle(T.dim)
            Spacer(); Text(v).font(.system(size: 11, weight: .medium)).foregroundStyle(T.text) }
    }
    func check(_ l: String, _ b: Binding<Bool>) -> some View {
        HStack { Text(l).font(.system(size: 11)).foregroundStyle(T.text); Spacer()
            Button { b.wrappedValue.toggle() } label: {
                RoundedRectangle(cornerRadius: 3).fill(b.wrappedValue ? T.text : .clear)
                    .overlay(RoundedRectangle(cornerRadius: 3).stroke(T.stroke, lineWidth: 1))
                    .overlay(Image(systemName: "checkmark").font(.system(size: 7, weight: .black))
                        .foregroundStyle(.black).opacity(b.wrappedValue ? 1 : 0))
                    .frame(width: 13, height: 13)
            }.buttonStyle(.plain) }
    }
    func toggle(_ l: String, _ b: Binding<Bool>) -> some View {
        Toggle(isOn: b) { Text(l).font(.system(size: 11)).foregroundStyle(T.text) }
            .tint(.white).toggleStyle(.switch).scaleEffect(0.7)
    }
    func slider(_ l: String, _ v: Binding<Double>, _ r: ClosedRange<Double>) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(l).font(.system(size: 11)).foregroundStyle(T.dim)
            Slider(value: v, in: r).tint(.white).scaleEffect(y: 0.6)
        }
    }
}

struct Card<C: View>: View {
    let title: String
    @Binding var on: Bool
    @ViewBuilder var body: C
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack { Text(title).font(.system(size: 12, weight: .bold)).foregroundStyle(T.text)
                Spacer(); Toggle("", isOn: $on).labelsHidden().tint(.white)
                    .toggleStyle(.switch).scaleEffect(0.68) }
            body
        }
        .padding(12)
        .background(RoundedRectangle(cornerRadius: 14).fill(T.card))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(T.stroke, lineWidth: 1))
    }
}

@_cdecl("KMakeOverlay")
public func KMakeOverlay() -> UIViewController {
    let vc = UIHostingController(rootView: OverlayRoot())
    vc.view.backgroundColor = .clear
    return vc
}

@_cdecl("KFeatStart")
public func KFeatStart() { Feat.start() }
