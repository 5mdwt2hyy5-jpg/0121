import SwiftUI
import UIKit

struct BeautyFullPreviewView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    let scheme: BeautyScheme

    @State private var screen: PreviewScreen = .chat

    enum PreviewScreen: String, CaseIterable, Identifiable {
        case chat
        case tabBar
        case search
        case profile

        var id: String { rawValue }

        var titleKey: L10nKey {
            switch self {
            case .chat: .beautyPreviewScreenChat
            case .tabBar: .beautyPreviewScreenTabBar
            case .search: .beautyPreviewScreenSearch
            case .profile: .beautyPreviewScreenProfile
            }
        }
    }

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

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

    private var navigation: Color {
        scheme.navigationHex.flatMap(Color.init(hex:)) ?? primary.opacity(0.18)
    }

    private var bubbleColor: Color {
        scheme.bubbleHex.flatMap(Color.init(hex:)) ?? primary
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

    private var barRadius: CGFloat {
        switch scheme.buttonStyle {
        case .capsule: 999
        case .minimal: 6
        default: 14
        }
    }

    private var barBackground: AnyShapeStyle {
        scheme.glassMaterial == true
            ? AnyShapeStyle(Material.ultraThinMaterial)
            : AnyShapeStyle(secondary.opacity(0.25 * opacity))
    }

    private var displayTitle: String {
        scheme.trimmedName.isEmpty
            ? scheme.channel.displayName.value(for: language)
            : scheme.trimmedName
    }

    var body: some View {
        VStack(spacing: scheme.spacing ?? GlassTheme.Spacing.sm) {
            Picker(selection: $screen) {
                ForEach(PreviewScreen.allCases) { screen in
                    Text(l10n.t(screen.titleKey)).tag(screen)
                }
            } label: {
                Text(l10n.t(.beautyFullPreview))
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, GlassTheme.Layout.contentPadding)

            ScrollView {
                canvas
                    .padding(.horizontal, GlassTheme.Layout.contentPadding)
                    .padding(.vertical, GlassTheme.Spacing.sm)
            }

            Text(l10n.t(.beautyPreviewCaption))
                .font(.caption2)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, GlassTheme.Layout.contentPadding)
                .padding(.bottom, GlassTheme.Spacing.sm)
        }
        .background(ScreenBackground())
        .navigationTitle(l10n.t(.beautyFullPreview))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(l10n.t(.commonClose)) { dismiss() }
            }
        }
    }

    private var canvas: some View {
        ZStack {
            if let wallpaper {
                Image(uiImage: wallpaper)
                    .resizable()
                    .scaledToFill()
            } else {
                background
            }

            VStack(spacing: scheme.spacing ?? GlassTheme.Spacing.sm) {
                screenContent
            }
            .padding(GlassTheme.Spacing.md)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 460)
        .clipShape(RoundedRectangle(cornerRadius: scheme.cornerRadius, style: .continuous))
        .overlay(alignment: .topLeading) {
            StatusPill(text: l10n.t(.beautyPreviewBadge), tone: .info)
                .padding(GlassTheme.Spacing.sm)
        }
        .overlay(
            RoundedRectangle(cornerRadius: scheme.cornerRadius, style: .continuous)
                .strokeBorder(GlassTheme.Palette.stroke, lineWidth: 0.5)
        )
    }

    @ViewBuilder
    private var screenContent: some View {
        switch screen {
        case .chat:
            chatScreen
        case .tabBar:
            tabBarScreen
        case .search:
            searchScreen
        case .profile:
            profileScreen
        }
    }

    private var chatScreen: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.xs) {
            HStack(spacing: GlassTheme.Spacing.xs) {
                Text(displayTitle)
                    .font(textFont(size: 15, weight: .semibold))
                    .foregroundStyle(textColor)
                Spacer(minLength: 0)
                Image(systemName: "ellipsis")
                    .foregroundStyle(textColor)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                navigation,
                in: RoundedRectangle(cornerRadius: max(8, scheme.cornerRadius * 0.6), style: .continuous)
            )

            bubble(LocalizedText(zhHans: "在吗？", en: "You there?").value(for: language), incoming: true)
            bubble(LocalizedText(zhHans: "在的，稍等。", en: "Yes, one moment.").value(for: language), incoming: false)
            bubble(LocalizedText(zhHans: "这是 GlassKit 的聊天界面预览。", en: "This is GlassKit's chat preview.").value(for: language), incoming: true)
            Spacer(minLength: 0)

            HStack(spacing: GlassTheme.Spacing.xs) {
                Text(LocalizedText(zhHans: "输入消息…", en: "Message…").value(for: language))
                    .font(textFont(size: 13))
                    .foregroundStyle(GlassTheme.Palette.textTertiary)
                Spacer()
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundStyle(primary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                barBackground,
                in: RoundedRectangle(cornerRadius: barRadius, style: .continuous)
            )
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private var tabBarScreen: some View {
        VStack(spacing: scheme.spacing ?? GlassTheme.Spacing.sm) {
            ForEach(0..<4, id: \.self) { index in
                HStack(spacing: GlassTheme.Spacing.sm) {
                    Circle()
                        .fill(primary.opacity(0.22))
                        .frame(width: 30, height: 30)
                    VStack(alignment: .leading, spacing: 3) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(GlassTheme.Palette.textSecondary.opacity(0.45))
                            .frame(width: 110, height: 7)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(GlassTheme.Palette.textTertiary.opacity(0.30))
                            .frame(width: 70, height: 6)
                    }
                    Spacer()
                }
            }
            Spacer(minLength: 0)
            HStack {
                ForEach(["message", "person.2", "safari", "person.crop.circle"], id: \.self) { symbol in
                    VStack(spacing: 3) {
                        Image(systemName: symbol)
                            .font(.system(size: 16))
                        Text(symbol.prefix(1))
                            .font(.system(size: 8))
                            .hidden()
                    }
                    .foregroundStyle(primary)
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.vertical, 8)
            .background(barBackground, in: Capsule())
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private var searchScreen: some View {
        VStack(alignment: .leading, spacing: GlassTheme.Spacing.sm) {
            HStack(spacing: GlassTheme.Spacing.xs) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                Text(LocalizedText(zhHans: "搜索", en: "Search").value(for: language))
                    .font(textFont(size: 13))
                    .foregroundStyle(GlassTheme.Palette.textTertiary)
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 9)
            .background(barBackground, in: Capsule())

            ForEach(0..<5, id: \.self) { index in
                HStack(spacing: GlassTheme.Spacing.sm) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(primary.opacity(0.20))
                        .frame(width: 34, height: 34)
                    VStack(alignment: .leading, spacing: 4) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(GlassTheme.Palette.textSecondary.opacity(0.40))
                            .frame(width: CGFloat(120 - index * 12), height: 7)
                        RoundedRectangle(cornerRadius: 3)
                            .fill(GlassTheme.Palette.textTertiary.opacity(0.28))
                            .frame(width: 70, height: 6)
                    }
                    Spacer()
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var profileScreen: some View {
        VStack(spacing: scheme.spacing ?? GlassTheme.Spacing.sm) {
            Group {
                if let icon {
                    Image(uiImage: icon)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "person.crop.circle.fill")
                        .resizable()
                        .foregroundStyle(primary.opacity(0.7))
                }
            }
            .frame(width: 74, height: 74)
            .clipShape(Circle())
            .overlay(Circle().strokeBorder(Color.white.opacity(0.6), lineWidth: 2))

            Text(LocalizedText(zhHans: "昵称", en: "Nickname").value(for: language))
                .font(textFont(size: 16, weight: .semibold))
                .foregroundStyle(textColor)

            VStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { index in
                    HStack {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(GlassTheme.Palette.textSecondary.opacity(0.35))
                            .frame(width: 64, height: 7)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundStyle(GlassTheme.Palette.textTertiary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 12)

                    if index < 2 {
                        DividerLine()
                    }
                }
            }
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: max(8, scheme.cornerRadius * 0.8), style: .continuous))

            Spacer(minLength: 0)
        }
    }

    private func textFont(size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size * scheme.fontScale, weight: weight, design: scheme.font.design)
    }

    private func bubble(_ text: String, incoming: Bool) -> some View {
        HStack {
            if !incoming { Spacer(minLength: 44) }
            Text(text)
                .font(textFont(size: 13))
                .foregroundStyle(textColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    incoming
                        ? barBackground
                        : AnyShapeStyle(bubbleColor.opacity(0.30 * opacity)),
                    in: RoundedRectangle(cornerRadius: bubbleRadius, style: .continuous)
                )
            if incoming { Spacer(minLength: 44) }
        }
    }
}
