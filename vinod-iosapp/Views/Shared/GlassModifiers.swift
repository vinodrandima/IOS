import SwiftUI

/// A beautiful glowing background that provides context for the glassmorphism effect.
struct GlassBackgroundView: View {
    var body: some View {
        ZStack {
            // Base background adaptive to system theme
            Color(.systemGroupedBackground)
                .ignoresSafeArea()
            
            // Subtle overall gradient
            LinearGradient(
                colors: [
                    Color.blue.opacity(0.12),
                    Color.purple.opacity(0.12),
                    Color.pink.opacity(0.04)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Glowing blurred ambient circles
            GeometryReader { geometry in
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.25))
                        .frame(width: 320, height: 320)
                        .blur(radius: 80)
                        .offset(x: -80, y: -100)
                    
                    Circle()
                        .fill(Color.purple.opacity(0.2))
                        .frame(width: 350, height: 350)
                        .blur(radius: 90)
                        .offset(x: geometry.size.width - 200, y: geometry.size.height / 3)
                    
                    Circle()
                        .fill(Color.pink.opacity(0.15))
                        .frame(width: 280, height: 280)
                        .blur(radius: 70)
                        .offset(x: 40, y: geometry.size.height - 250)
                }
            }
        }
    }
}

/// A container modifier that applies a premium frosted glass look with a reflective edge.
struct GlassmorphicStyle: ViewModifier {
    var cornerRadius: CGFloat
    
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                .white.opacity(0.45),
                                .white.opacity(0.15),
                                .clear,
                                .white.opacity(0.15),
                                .white.opacity(0.3)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.2
                    )
            )
            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 8)
    }
}

extension View {
    /// Applies a premium liquid glassmorphism style to the view.
    func glassmorphic(cornerRadius: CGFloat = 16) -> some View {
        self.modifier(GlassmorphicStyle(cornerRadius: cornerRadius))
    }
}
