import SwiftUI
import UIKit

/// Single source of truth for colours, spacing, radii and typography.
/// Everything is semantic so light and dark mode follow the system.
enum GlassTheme {
    enum Palette {
        /// Pure white in light mode, system black in dark mode.
        static let background = Color(uiColor: .systemBackground)
        static let groupedBackground = Color(uiColor: .secondarySystemBackground)

        /// Desaturated light blue. Deliberately not saturated and never purple.
        static let accent = Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.55, green: 0.75, blue: 0.94, alpha: 1.0)
                : UIColor(red: 0.36, green: 0.60, blue: 0.85, alpha: 1.0)
        })

        static let accentSoft = accent.opacity(0.12)
        static let glassTint = accent.opacity(0.10)

        static let stroke = Color(uiColor: .separator).opacity(0.30)
        static let textPrimary = Color(uiColor: .label)
        static let textSecondary = Color(uiColor: .secondaryLabel)
        static let textTertiary = Color(uiColor: .tertiaryLabel)

        static let success = Color(uiColor: .systemGreen)
        static let warning = Color(uiColor: .systemOrange)
        static let danger = Color(uiColor: .systemRed)
        static let info = Color(uiColor: .systemBlue)
    }

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 28
    }

    enum Radius {
        static let sm: CGFloat = 10
        static let md: CGFloat = 16
        static let lg: CGFloat = 22
        static let xl: CGFloat = 28
    }

    enum Layout {
        static let contentPadding = Spacing.md
        static let maxContentWidth: CGFloat = 720
        static let cardPadding = Spacing.md
    }

    static func font(_ style: Font.TextStyle, design: Font.Design = .default, weight: Font.Weight? = nil) -> Font {
        if let weight {
            return .system(style, design: design, weight: weight)
        }
        return .system(style, design: design)
    }
}

/// The light blue wash behind content. Kept subtle so cards stay readable in
/// both colour schemes.
struct ScreenBackground: View {
    var body: some View {
        ZStack {
            GlassTheme.Palette.background
            LinearGradient(
                colors: [
                    GlassTheme.Palette.accent.opacity(0.10),
                    GlassTheme.Palette.accent.opacity(0.02),
                    Color.clear
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .ignoresSafeArea()
    }
}

#Preview("Screen background") {
    ScreenBackground()
}
