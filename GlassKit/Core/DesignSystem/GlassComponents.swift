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
            .background(
                RoundedRectangle(cornerRadius: GlassPolicy.cardCornerRadius, style: .continuous)
                    .fill(GlassTheme.Palette.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: GlassPolicy.cardCornerRadius, style: .continuous)
                    .strokeBorder(GlassTheme.Palette.stroke.opacity(0.6), lineWidth: 0.5)
            )
    }
}

struct SectionHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(GlassTheme.Palette.textSecondary)
            if let subtitle {
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textTertiary)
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
                .font(.body)
                .foregroundStyle(GlassTheme.Palette.textPrimary)
            Spacer(minLength: GlassTheme.Spacing.sm)
            Text(value)
                .font(monospaced ? .system(.subheadline, design: .monospaced) : .body)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 8)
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

/// The only risk communication in the new design: one line at the top of the
/// screen. There is no dedicated risk page.
struct RiskNoticeBanner: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.caption)
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.footnote)
        .foregroundStyle(GlassTheme.Palette.warning)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Small floating action button. Uses Liquid Glass on iOS 26+ and a native
/// material circle on older systems.
struct FloatingGlassButton: View {
    let symbolName: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbolName)
                .font(.title2.weight(.semibold))
                .foregroundStyle(GlassTheme.Palette.accent)
                .frame(width: 52, height: 52)
                .glassCircle()
                .shadow(color: Color.black.opacity(0.12), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}