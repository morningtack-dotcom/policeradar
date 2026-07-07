import SwiftUI

/// Тонкая шахматная (police checker) полоса-разделитель — фирменный акцент интерфейса.
struct PoliceCheckerDivider: View {
    var height: CGFloat = 6
    var squareSize: CGFloat = 10
    var colorA: Color = PRColor.primaryBlue
    var colorB: Color = .white

    var body: some View {
        GeometryReader { geo in
            let count = max(Int(geo.size.width / squareSize), 1)
            HStack(spacing: 0) {
                ForEach(0..<count, id: \.self) { i in
                    (i % 2 == 0 ? colorA : colorB)
                        .frame(width: squareSize, height: height)
                }
            }
        }
        .frame(height: height)
    }
}

/// Лёгкая пульсация в сине-красных тонах для live-статусов (отсылка к маячкам, без агрессивного мигания).
struct PulseEffect: ViewModifier {
    @State private var animate = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(animate ? 1.4 : 1.0)
            .opacity(animate ? 0.4 : 1.0)
            .animation(.easeInOut(duration: 1.0).repeatForever(autoreverses: true), value: animate)
            .onAppear { animate = true }
    }
}
