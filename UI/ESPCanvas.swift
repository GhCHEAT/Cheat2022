import SwiftUI

struct ESPCanvas: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { _ in
            Canvas { ctx, _ in
                let n = Int(g_entCount.load())
                guard n > 0 else { return }
                for i in 0..<n {
                    let e = withUnsafePointer(to: g_ents[i]) { $0.pointee }
                    let r = CGRect(x: CGFloat(e.x - e.w / 2), y: CGFloat(e.y - e.h),
                                   width: CGFloat(e.w), height: CGFloat(e.h))
                    if g_set.espBox {
                        ctx.stroke(Path(r), with: .color(.white.opacity(0.9)), lineWidth: 1.2)
                    }
                    if g_set.espHp {
                        let p = max(0, min(1, Double(e.hp) / 100.0))
                        let bar = CGRect(x: r.minX - 5, y: r.maxY - r.height * p,
                                         width: 2.5, height: r.height * p)
                        ctx.fill(Path(bar), with: .color(.white))
                    }
                    if g_set.espName || g_set.espDist {
                        var txt = ""
                        if g_set.espDist { txt += String(format: "%.0fm", e.dist) }
                        ctx.draw(Text(txt).font(.system(size: 9, weight: .bold)).foregroundColor(.white),
                                 at: CGPoint(x: r.midX, y: r.minY - 6))
                    }
                    if g_set.espSkel {
                        let cx = r.midX, ty = r.minY + r.height * 0.12
                        var p = Path()
                        p.move(to: CGPoint(x: cx, y: ty)); p.addLine(to: CGPoint(x: cx, y: ty + r.height * 0.3))
                        p.move(to: CGPoint(x: cx - r.width * 0.5, y: ty + r.height * 0.3))
                        p.addLine(to: CGPoint(x: cx + r.width * 0.5, y: ty + r.height * 0.3))
                        p.move(to: CGPoint(x: cx, y: ty + r.height * 0.3))
                        p.addLine(to: CGPoint(x: cx - r.width * 0.35, y: r.maxY))
                        p.move(to: CGPoint(x: cx, y: ty + r.height * 0.3))
                        p.addLine(to: CGPoint(x: cx + r.width * 0.35, y: r.maxY))
                        ctx.stroke(p, with: .color(.white.opacity(0.75)), lineWidth: 1)
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}
