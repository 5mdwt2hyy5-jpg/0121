import SwiftUI
import UIKit

/// A richer mock of the target chat screen. It is a simulation rendered inside
/// the app, and the label makes that explicit. Tap it to open the full preview.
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

    private var navigationColor: Color {
        scheme.navigationHex.flatMap(Color.init(hex:)) ?? primary.opacity(0.16)
    }

    private var opacity: Double { scheme.opacity ?? 1.0 }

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

            chatMock
                .frame(height: 238)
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

            Label(
                LocalizedText(zhHans: "点击查看全屏预览", en: "Tap for full preview").value(for: language),
                systemImage: "hand.tap"
            )
            .font(.caption2)
            .foregroundStyle(GlassTheme.Palette.accent)
        }
        .padding(GlassTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(GlassTheme.Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).strokeBorder(GlassTheme.Palette.stroke.opacity(0.6), lineWidth: 0.5))
    }

    // MARK: - Chat mock

    private var chatMock: some View {
        ZStack {
            if let wallpaper {
                Image(uiImage: wallpaper)
                    .resizable()
                    .scaledToFill()
            } else {
                LinearGradient(
                    colors: [background, secondary.opacity(0.18)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }

            VStack(spacing: 0) {
                navigationBar
                VStack(alignment: .leading, spacing: max(4, scheme.spacing ?? 6)) {
                    bubbleRow(
                        LocalizedText(zhHans: "在吗？", en: "You there?").value(for: language),
                        incoming: true,
                        avatar: "🙂"
                    )
                    bubbleRow(
                        LocalizedText(zhHans: "在的，稍等。", en: "Yes, one moment.").value(for: language),
                        incoming: false,
                        avatar: "Me"
                    )
                    bubbleRow(
                        LocalizedText(zhHans: "这是模拟预览，不是客户端效果。", en: "This is a simulation, not a client result.").value(for: language),
                        incoming: true,
                        avatar: "🙂"
                    )
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 10)
                .padding(.top, 10)

                inputBar
            }
        }
    }

    private var navigationBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "chevron.left")
                .font(.caption.weight(.semibold))
            Text(displayName)
                .font(.system(size: 13 * scheme.fontScale, weight: .semibold, design: scheme.font.design))
                .lineLimit(1)
            Spacer()
            Image(systemName: "ellipsis")
                .font(.caption)
            Image(systemName: "square.and.pencil")
                .font(.caption)
        }
        .foregroundStyle(textColor)
        .padding(.horizontal, 12)
        .padding(.vertical, 9)
        .background(navigationColor)
    }

    private var inputBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "plus.circle")
                .foregroundStyle(textColor.opacity(0.65))
            Text(LocalizedText(zhHans: "输入消息…", en: "Message…").value(for: language))
                .font(.system(size: 11 * scheme.fontScale, design: scheme.font.design))
                .foregroundStyle(textColor.opacity(0.45))
            Spacer()
            Image(systemName: "arrow.up.circle.fill")
                .foregroundStyle(primary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 7)
        .background(
            scheme.glassMaterial == true
                ? AnyShapeStyle(Material.ultraThinMaterial)
                : AnyShapeStyle(background.opacity(0.92)),
            in: RoundedRectangle(cornerRadius: scheme.buttonStyle == .capsule ? 999 : (scheme.buttonStyle == .minimal ? 8 : 16), style: .continuous)
        )
        .padding(8)
    }

    private func bubbleRow(_ text: String, incoming: Bool, avatar: String) -> some View {
        HStack(alignment: .bottom, spacing: 6) {
            if !incoming { Spacer(minLength: 44) }
            if incoming { avatarView(avatar) }
            bubble(text, incoming: incoming)
            if !incoming { avatarView(avatar) }
            if incoming { Spacer(minLength: 44) }
        }
    }

    private func avatarView(_ label: String) -> some View {
        Text(label)
            .font(.system(size: 9, weight: .semibold))
            .foregroundStyle(.white)
            .frame(width: 24, height: 24)
            .background(primary.opacity(0.85), in: Circle())
            .overlay(Circle().strokeBorder(.white.opacity(0.6), lineWidth: 1))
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

        return Text(text)
            .font(.system(size: 11.5 * scheme.fontScale, design: scheme.font.design))
            .foregroundStyle(textColor)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background {
                if let image {
                    Image(uiImage: image)
                        .resizable(capInsets: EdgeInsets(top: inset, leading: inset, bottom: inset, trailing: inset), resizingMode: .stretch)
                        .clipShape(shape)
                } else if scheme.glassMaterial == true {
                    shape.fill(Material.ultraThinMaterial)
                } else {
                    shape.fill(tint.opacity(0.38 * opacity))
                }
            }
    }
}
