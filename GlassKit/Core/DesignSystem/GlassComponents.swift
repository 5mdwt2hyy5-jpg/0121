import SwiftUI

struct GlassCard<Content: View>: View {
    private let cornerRadius: CGFloat
    private let content: Content

    init(cornerRadius: CGFloat = GlassTheme.Radius.lg, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.content = content()
    }

    var body: some View {
        content
            .padding(GlassTheme.Layout.cardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassSurface(cornerRadius: cornerRadius)
    }
}

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.headline)
                .foregroundStyle(GlassTheme.Palette.textPrimary)
            if let subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// Small pill used for statuses. Semantic tones only, no custom colours.
struct StatusPill: View {
    enum Tone {
        case neutral, success, warning, danger, info
    }

    let text: String
    var tone: Tone = .neutral

    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(foreground)
            .background(foreground.opacity(0.14), in: Capsule())
    }

    private var foreground: Color {
        switch tone {
        case .neutral: GlassTheme.Palette.textSecondary
        case .success: GlassTheme.Palette.success
        case .warning: GlassTheme.Palette.warning
        case .danger: GlassTheme.Palette.danger
        case .info: GlassTheme.Palette.info
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    var monospaced: Bool = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.sm) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
            Spacer(minLength: GlassTheme.Spacing.sm)
            Text(value)
                .font(monospaced ? .system(.subheadline, design: .monospaced) : .subheadline)
                .foregroundStyle(GlassTheme.Palette.textPrimary)
                .multilineTextAlignment(.trailing)
        }
    }
}

struct EmptyStateView: View {
    let systemImage: String
    let title: String
    let message: String

    var body: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.xs) {
            HStack(spacing: GlassTheme.Spacing.xs) {
                Image(systemName: systemImage)
                    .foregroundStyle(GlassTheme.Palette.accent)
                Text(title)
                    .font(.subheadline.weight(.semibold))
            }
            Text(message)
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// A clearly non-interactive row for a feature that ships in a later phase.
/// It exists so users never see a button that does nothing.
struct PlannedFeatureNote: View {
    let title: String
    let detail: String
    let stage: String

    var body: some View {
        HStack(alignment: .top, spacing: GlassTheme.Spacing.sm) {
            Image(systemName: "hourglass")
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .font(.footnote)
            VStack(alignment: .leading, spacing: GlassTheme.Spacing.xxs) {
                HStack(alignment: .firstTextBaseline) {
                    Text(title)
                        .font(.subheadline.weight(.medium))
                    Spacer(minLength: GlassTheme.Spacing.xs)
                    StatusPill(text: stage, tone: .neutral)
                }
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct DividerLine: View {
    var body: some View {
        Rectangle()
            .fill(GlassTheme.Palette.stroke)
            .frame(height: 0.5)
    }
}
