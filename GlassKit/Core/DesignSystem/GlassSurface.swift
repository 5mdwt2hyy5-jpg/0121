import SwiftUI

/// Chooses the control family for the running system:
/// - iOS 26 / 27: native Liquid Glass (`glassEffect`, `.glass` button styles).
/// - iOS 17–25: system thin material and bordered controls.
/// The page layout and colours are shared; only the platform controls differ.
enum SystemTier {
    case iOS27
    case iOS26
    case legacy
}

enum GlassPolicy {
    /// Three explicit runtime tiers: iOS 27+, iOS 26, and iOS 18 or older.
    /// iOS 27 uses the newest system controls available at runtime; this binary
    /// cannot reference SDK 27-only symbols, so it shares the proven iOS 26
    /// glass APIs and geometry until a newer SDK is available.
    static var tier: SystemTier {
        if #available(iOS 27.0, *) { return .iOS27 }
        if #available(iOS 26.0, *) { return .iOS26 }
        return .legacy
    }

    static var usesLiquidGlass: Bool {
        if #available(iOS 26.0, *) { return true }
        return false
    }

    static var cardCornerRadius: CGFloat {
        switch tier {
        case .iOS27: 28
        case .iOS26: 26
        case .legacy: 22
        }
    }
}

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
                .glassEffect(.regular.tint(tint ?? .clear), in: shape)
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

    /// Uses the native Liquid Glass button styles on iOS 26+, and the standard
    /// bordered styles everywhere else. The page layout is unchanged.
    @ViewBuilder
    func glassButtonStyle(prominent: Bool = false) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            if prominent {
                self.buttonStyle(.glassProminent)
            } else {
                self.buttonStyle(.glass)
            }
        } else {
            fallbackButtonStyle(prominent: prominent)
        }
        #else
        fallbackButtonStyle(prominent: prominent)
        #endif
    }

    @ViewBuilder
    private func fallbackButtonStyle(prominent: Bool) -> some View {
        if prominent {
            self.buttonStyle(.borderedProminent)
        } else {
            self.buttonStyle(.bordered)
        }
    }

    /// Circular floating action surface. This is one of the few places that
    /// keeps Liquid Glass on iOS 26+; older systems use the material fallback.
    @ViewBuilder
    func glassCircle() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.interactive(), in: Circle())
        } else {
            self.background(.ultraThinMaterial, in: Circle())
        }
        #else
        self.background(.ultraThinMaterial, in: Circle())
        #endif
    }

    /// Capsule-shaped glass for status pills. Tint is semantic, not decorative.
    @ViewBuilder
    func glassPill(tint: Color) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.tint(tint), in: Capsule())
        } else {
            self.background(tint, in: Capsule())
        }
        #else
        self.background(tint, in: Capsule())
        #endif
    }
}
