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

    private var primary: Color {
        scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color
    }

    private var secondary: Color {
        scheme.secondaryHex.flatMap(Color.init(hex:)) ?? primary.opacity(0.65)
    }

    private var background: Color {
        scheme.backgroundHex.flatMap(Color.init(hex:)) ?? scheme.background.color
    }

    private var bubbleColor: Color {
        scheme.bubbleHex.flatMap(Color.init(hex:)) ?? primary
    }

    private var incomingColor: Color {
        scheme.leftBubbleHex.flatMap(Color.init(hex:)) ?? bubbleColor
    }

    private var outgoingColor: Color {
        scheme.rightBubbleHex.flatMap(Color.init(hex:)) ?? bubbleColor
    }

    private var textColor: Color {
        scheme.fontHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.textPrimary
    }

    private var opacity: Double { scheme.opacity ?? 1.0 }

    private var bubbleRadius: CGFloat {
        switch scheme.bubbleStyle {
        case .capsule: 999
        case .minimal: 6
        default: max(6, scheme.cornerRadius * 0.7)
        }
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
                        .fill(background)
                        .opacity(opacity)
                }

                VStack(alignment: .leading, spacing: scheme.spacing ?? GlassTheme.Spacing.xs) {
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
                    .fill(primary)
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
        .background(GlassTheme.Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GlassTheme.Palette.stroke.opacity(0.6), lineWidth: 0.5))
    }

    private func bubble(_ text: String, incoming: Bool) -> some View {
        let style = incoming ? scheme.leftBubbleStyle : scheme.rightBubbleStyle
        let radius: CGFloat = {
            switch style {
            case .capsule: 999
            case .minimal: 6
            default: max(6, scheme.cornerRadius * 0.7)
            }
        }()
        let tint = incoming ? incomingColor : outgoingColor
        let imageID = incoming ? scheme.leftBubbleImageID : scheme.rightBubbleImageID
        let image = imageID.flatMap { container.assetLibrary.asset(id: $0) }.flatMap { container.assetLibrary.image(for: $0) }
        let inset = CGFloat(scheme.bubbleImageInset ?? 18)
        let shape = RoundedRectangle(cornerRadius: radius, style: .continuous)

        return HStack {
            if !incoming { Spacer(minLength: 48) }
            Text(text)
                .font(.system(size: 13 * scheme.fontScale, design: scheme.font.design))
                .foregroundStyle(textColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background {
                    if let image {
                        Image(uiImage: image)
                            .resizable(capInsets: EdgeInsets(top: inset, leading: inset, bottom: inset, trailing: inset), resizingMode: .stretch)
                            .clipShape(shape)
                    } else if scheme.glassMaterial == true {
                        shape.fill(Material.ultraThinMaterial)
                    } else {
                        shape.fill(tint.opacity(0.30 * opacity))
                    }
                }
            if incoming { Spacer(minLength: 48) }
        }
    }
}
