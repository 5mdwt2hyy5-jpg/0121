import SwiftUI

/// Native glass material. On iOS 26 with a Swift 6.2+ toolchain this is the
/// system Liquid Glass effect; every other combination falls back to the system
/// thin material with the same tint. We never draw a fake bar or a hand made
/// blur, and the tab bar itself always remains the system TabView bar.
struct GlassSurfaceModifier: ViewModifier {
    var cornerRadius: CGFloat = GlassTheme.Radius.lg
    var tint: Color? = GlassTheme.Palette.glassTint

    @ViewBuilder
    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)

        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            content
                .glassEffect(.regular.tint(tint), in: shape)
                .overlay(shape.strokeBorder(GlassTheme.Palette.stroke, lineWidth: 0.5))
        } else {
            fallback(content, shape: shape)
        }
        #else
        fallback(content, shape: shape)
        #endif
    }

    private func fallback(_ content: Content, shape: RoundedRectangle) -> some View {
        content
            .background(.ultraThinMaterial, in: shape)
            .background(shape.fill(GlassTheme.Palette.background.opacity(0.55)))
            .overlay(shape.strokeBorder(GlassTheme.Palette.stroke, lineWidth: 0.5))
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
    }
}

extension View {
    func glassSurface(
        cornerRadius: CGFloat = GlassTheme.Radius.lg,
        tint: Color? = GlassTheme.Palette.glassTint
    ) -> some View {
        modifier(GlassSurfaceModifier(cornerRadius: cornerRadius, tint: tint))
    }
}
