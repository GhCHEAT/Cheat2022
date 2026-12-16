import SwiftUI

extension View {
    @ViewBuilder func glass(radius: CGFloat) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.tint(.black.opacity(0.5)), in: .rect(cornerRadius: radius))
        } else {
            self.background(VisualEffectBlur(style: .systemUltraThinMaterialDark)
                .clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous)))
                .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(LinearGradient(colors: [T.rim, .white.opacity(0.04)],
                            startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
                .shadow(color: .black.opacity(0.65), radius: 26, y: 10)
        }
    }
    @ViewBuilder func glassCircle() -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.tint(.black.opacity(0.5)), in: .circle)
        } else {
            self.background(VisualEffectBlur(style: .systemUltraThinMaterialDark).clipShape(Circle()))
                .overlay(Circle().stroke(T.rim, lineWidth: 1))
        }
    }
}

struct VisualEffectBlur: UIViewRepresentable {
    let style: UIBlurEffect.Style
    func makeUIView(context: Context) -> UIVisualEffectView { UIVisualEffectView(effect: UIBlurEffect(style: style)) }
    func updateUIView(_ v: UIVisualEffectView, context: Context) {}
}
