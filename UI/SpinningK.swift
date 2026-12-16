import SwiftUI

struct SpinningK: View {
    @State private var spin = false
    var onTap: () -> Void
    var body: some View {
        ZStack {
            ForEach(0..<3) { i in
                Text("K").font(.system(size: 26, weight: .black, design: .rounded))
                    .foregroundStyle(.white.opacity(0.30 - Double(i) * 0.09)).blur(radius: 1.3)
                    .rotationEffect(.degrees(spin ? 360 + Double(i) * 20 : Double(i) * 20))
            }
            Text("K").font(.system(size: 26, weight: .black, design: .rounded))
                .foregroundStyle(.white).shadow(color: .white.opacity(0.9), radius: 10)
                .rotationEffect(.degrees(spin ? 360 : 0))
        }
        .frame(width: 64, height: 64)
        .glassCircle()
        .overlay(Circle().stroke(T.rim, lineWidth: 1))
        .onAppear { withAnimation(.linear(duration: 2.4).repeatForever(autoreverses: false)) { spin = true } }
        .onTapGesture { onTap() }
    }
}
