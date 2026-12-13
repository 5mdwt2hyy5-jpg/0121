import SwiftUI
import UIKit

/// A preview of the preset rendered with GlassKit's own sample content. It is
/// clearly labelled so it can never be mistaken for a modified WeChat or QQ.
struct BeautyPreviewCard: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    let scheme: BeautyScheme

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    private var displayName: String {
        scheme.trimmedName.isEmpty
            ? scheme.channel.displayName.value(for: language)
            : scheme.trimmedName
    }

    private var wallpaper: UIImage? {
        guard let id = scheme.backgroundAssetID,
              let asset = container.assetLibrary.asset(id: id) else { return nil }
        return container.assetLibrary.image(for: asset)
    }

    private var icon: UIImage? {
        guard let id = scheme.iconAssetID,
              let asset = container.assetLibrary.asset(id: id) else { return nil }
        return container.assetLibrary.image(for: asset)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            HStack(alignment: .center, spacing: GlassTheme.Spacing.xs) {
                if let icon {
                    Image(uiImage: icon)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 22, height: 22)
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                }
                StatusPill(text: l10n.t(.beautyPreviewBadge), tone: .info)
                Spacer(minLength: GlassTheme.Spacing.sm)
                Text(displayName)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }

            ZStack {
                if let wallpaper {
                    Image(uiImage: wallpaper)
                        .resizable()
                        .scaledToFill()
                } else {
                    RoundedRectangle(cornerRadius: scheme.cornerRadius, style: .continuous)
                        .fill(scheme.background.color)
                }

                VStack(alignment: .leading, spacing: GlassTheme.Spacing.xs) {
                    bubble(LocalizedText(zhHans: "在吗？", en: "You there?").value(for: language), incoming: true)
                    bubble(LocalizedText(zhHans: "在的，稍等。", en: "Yes, one moment.").value(for: language), incoming: false)
                    bubble(LocalizedText(zhHans: "这个气泡颜色来自 GlassKit 预览。", en: "This bubble style is a GlassKit preview.").value(for: language), incoming: true)
                }
                .padding(GlassTheme.Spacing.md)
            }
            .frame(height: 170)
            .clipShape(RoundedRectangle(cornerRadius: scheme.cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: scheme.cornerRadius, style: .continuous)
                    .strokeBorder(GlassTheme.Palette.stroke, lineWidth: 0.5)
            )

            HStack(spacing: GlassTheme.Spacing.xxs) {
                Circle()
                    .fill(scheme.accent.color)
                    .frame(width: 8, height: 8)
                Text(scheme.accent.localizedTitle.value(for: language))
                Text("·")
                Text(scheme.font.localizedTitle.value(for: language))
                Text("·")
                Text("\(Int(scheme.cornerRadius)) pt")
                Text("·")
                Text("\(Int((scheme.fontScale * 100).rounded()))%")
            }
            .font(.caption2)
            .foregroundStyle(GlassTheme.Palette.textSecondary)
        }
        .padding(GlassTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassSurface()
    }

    private func bubble(_ text: String, incoming: Bool) -> some View {
        HStack {
            if !incoming { Spacer(minLength: 48) }
            Text(text)
                .font(.system(size: 13 * scheme.fontScale, design: scheme.font.design))
                .foregroundStyle(GlassTheme.Palette.textPrimary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    incoming
                        ? Color(uiColor: .secondarySystemBackground)
                        : scheme.accent.color.opacity(0.22),
                    in: RoundedRectangle(cornerRadius: max(6, scheme.cornerRadius * 0.7), style: .continuous)
                )
            if incoming { Spacer(minLength: 48) }
        }
    }
}
