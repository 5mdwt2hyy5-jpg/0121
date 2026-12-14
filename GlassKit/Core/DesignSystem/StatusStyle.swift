import SwiftUI
import UIKit

extension RiskLevel {
    var pillTone: StatusPill.Tone {
        switch self {
        case .low: .success
        case .medium: .warning
        case .high: .danger
        }
    }
}

extension CompatibilityStatus {
    var pillTone: StatusPill.Tone {
        switch self {
        case .notEvaluated: .neutral
        case .compatible: .success
        case .warning: .warning
        case .unsupported: .danger
        }
    }
}

extension SigningProfileKind {
    var pillTone: StatusPill.Tone {
        switch self {
        case .unsigned: .neutral
        case .development: .info
        case .adHoc: .info
        case .appStore: .success
        case .enterprise: .warning
        case .unreadable: .danger
        }
    }
}

extension CheckStatus {
    var pillTone: StatusPill.Tone {
        switch self {
        case .passed: .success
        case .info: .info
        case .warning: .warning
        case .failed: .danger
        }
    }
}

extension CoverageStatus {
    var pillTone: StatusPill.Tone {
        switch self {
        case .covered: .success
        case .incompatible: .warning
        case .missing: .danger
        }
    }
}

extension VerificationOutcome {
    var pillTone: StatusPill.Tone {
        switch self {
        case .notTested: .neutral
        case .works: .success
        case .partial: .warning
        case .broken: .danger
        }
    }
}

extension DetectionStatus {
    var pillTone: StatusPill.Tone {
        switch self {
        case .satisfied: .success
        case .needsConfig: .info
        case .unsatisfied, .failed: .danger
        case .researching: .warning
        case .notApplicable: .neutral
        }
    }
}

extension RequirementLevel {
    var pillTone: StatusPill.Tone {
        switch self {
        case .plugin: .info
        case .resign: .warning
        case .entitlement: .warning
        case .signingProfile: .warning
        case .unsupported: .neutral
        }
    }
}

extension BeautyAccent {
    var color: Color {
        Color(red: rgb.red, green: rgb.green, blue: rgb.blue)
    }
}

extension BeautyFontStyle {
    var design: Font.Design {
        switch self {
        case .system: .default
        case .rounded: .rounded
        case .serif: .serif
        case .monospaced: .monospaced
        }
    }
}

extension BeautyBackground {
    var color: Color {
        switch self {
        case .pureWhite: Color(uiColor: .systemBackground)
        case .paper: Color(uiColor: .secondarySystemBackground)
        case .mist: GlassTheme.Palette.accent.opacity(0.10)
        }
    }
}

/// A label with a trailing status pill, used across Home and Signing.
struct StatusRow: View {
    let label: String
    let value: String
    var tone: StatusPill.Tone = .neutral

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: GlassTheme.Spacing.sm) {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
            Spacer(minLength: GlassTheme.Spacing.sm)
            StatusPill(text: value, tone: tone)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A tappable row that switches tabs or pushes a screen. Uses the plain button
/// style so it stays a native list like row instead of a custom control.
struct QuickLinkRow: View {
    let symbolName: String
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: GlassTheme.Spacing.sm) {
                Image(systemName: symbolName)
                    .font(.body)
                    .foregroundStyle(GlassTheme.Palette.accent)
                    .frame(width: 24)
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(GlassTheme.Palette.textPrimary)
                Spacer(minLength: GlassTheme.Spacing.sm)
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(GlassTheme.Palette.textTertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
