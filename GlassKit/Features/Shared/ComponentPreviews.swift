import SwiftUI

/// Component-only previews. They show the actual component being edited
/// (bubbles, navigation bar, typography or bottom bar), not a whole fake app.
struct BubbleComponentPreview: View {
    @Environment(AppSettings.self) private var settings
    let scheme: BeautyScheme
    var dark: Bool = false
    var animated: Bool = false

    private var messages: [(String, Bool)] {
        let language = settings.language
        func t(_ zh: String, _ en: String) -> String { LocalizedText(zhHans: zh, en: en).value(for: language) }
        return [
            (t("短消息", "Short message"), true),
            (t("这是一条用于检查长文本、多行排版和装饰位置的消息，气泡不会被拉伸。", "A longer message used to check wrapping, multiline layout and decoration positions without stretching the bubble."), false),
            ("第一行\n第二行\n第三行", true)
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ForEach(messages.indices, id: \.self) { index in
                HStack(alignment: .bottom, spacing: 6) {
                    if messages[index].1 {
                        BubbleRenderer(text: messages[index].0, scheme: scheme, incoming: true, animate: animated)
                        Spacer(minLength: 20)
                    } else {
                        Spacer(minLength: 20)
                        BubbleRenderer(text: messages[index].0, scheme: scheme, incoming: false, animate: animated)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: dark
                    ? [Color.black.opacity(0.92), Color(red: 0.12, green: 0.13, blue: 0.16)]
                    : [Color(.secondarySystemBackground), Color(.systemBackground)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 22, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(dark ? 0.25 : 0.06), radius: 12, y: 5)
    }
}

struct NavigationBarComponentPreview: View {
    @Environment(AppSettings.self) private var settings
    let scheme: BeautyScheme
    let channel: SocialChannel

    private var navigationColor: Color {
        scheme.navigationHex.flatMap(Color.init(hex:)) ?? scheme.primaryHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.accent
    }

    private var textColor: Color {
        scheme.fontHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.textPrimary
    }

    private var background: Color {
        scheme.backgroundHex.flatMap(Color.init(hex:)) ?? Color(.systemGroupedBackground)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Text(channel.displayName.value(for: settings.language))
                    .font(.system(size: 16 * scheme.fontScale, weight: .semibold, design: scheme.font.design))
                Spacer()
                Image(systemName: "magnifyingglass")
                Image(systemName: "ellipsis")
            }
            .foregroundStyle(textColor)
            .padding(.horizontal, 14)
            .frame(height: 46)
            .background(
                scheme.glassMaterial == true
                    ? AnyShapeStyle(Material.ultraThinMaterial)
                    : AnyShapeStyle(navigationColor.opacity(0.28))
            )

            HStack(spacing: 7) {
                Image(systemName: "magnifyingglass")
                    .font(.caption)
                Text("搜索 / Search")
                    .font(.system(size: 12 * scheme.fontScale, design: scheme.font.design))
                Spacer()
            }
            .foregroundStyle(textColor.opacity(0.55))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }
}

struct FontComponentPreview: View {
    let scheme: BeautyScheme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("标题 Typography")
                .font(.system(size: 20 * scheme.fontScale, weight: .bold, design: scheme.font.design))
            Text("正文示例：消息文字、数字 123456 和标点，用来检查当前字体、字号比例与颜色。")
                .font(.system(size: 14 * scheme.fontScale, design: scheme.font.design))
            Text("辅助文字 Caption 12 pt")
                .font(.system(size: 11 * scheme.fontScale, design: scheme.font.design))
        }
        .foregroundStyle(scheme.fontHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.textPrimary)
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

struct BottomBarComponentPreview: View {
    @Environment(AppSettings.self) private var settings
    let scheme: BeautyScheme
    let channel: SocialChannel

    private var tabs: [(String, String)] {
        let language = settings.language
        func t(_ zh: String, _ en: String) -> String { LocalizedText(zhHans: zh, en: en).value(for: language) }
        if channel == .qq {
            return [(t("消息", "Messages"), "bubble.left.and.bubble.right.fill"), (t("联系人", "Contacts"), "person.2"), (t("动态", "Feed"), "circle.grid.3x3"), (t("我的", "Me"), "person")]
        }
        return [(t("微信", "Chats"), "message.fill"), (t("通讯录", "Contacts"), "person.2"), (t("发现", "Discover"), "safari"), (t("我", "Me"), "person")]
    }

    private var selected: Color {
        scheme.tabBarSelectedHex.flatMap(Color.init(hex:)) ?? scheme.primaryHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.accent
    }

    private var unselected: Color {
        scheme.tabBarIconHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.textSecondary
    }

    private var barBackground: Color {
        scheme.tabBarHex.flatMap(Color.init(hex:)) ?? scheme.backgroundHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.card
    }

    var body: some View {
        let widthFactor = min(1, max(0.55, scheme.tabBarWidth ?? 1.0))
        HStack(spacing: max(0, scheme.tabBarSpacing ?? 0)) {
            ForEach(tabs.indices, id: \.self) { index in
                VStack(spacing: 3) {
                    Image(systemName: tabs[index].1)
                        .font(.system(size: 18))
                    Text(tabs[index].0)
                        .font(.system(size: 10 * scheme.fontScale, design: scheme.font.design))
                }
                .foregroundStyle(index == 0 ? selected : unselected)
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .frame(height: max(44, scheme.tabBarHeight ?? 56))
        .padding(.horizontal, (1 - widthFactor) * 50)
        .background(
            scheme.tabBarGlass == true || scheme.glassMaterial == true
                ? AnyShapeStyle(Material.ultraThinMaterial)
                : AnyShapeStyle(barBackground)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
}

enum ComponentPreviewMode: String, CaseIterable, Identifiable {
    case bubble, navigation, font, bottomBar
    var id: String { rawValue }

    func title(_ language: AppLanguage) -> String {
        switch self {
        case .bubble: LocalizedText(zhHans: "气泡", en: "Bubbles").value(for: language)
        case .navigation: LocalizedText(zhHans: "导航栏", en: "Navigation").value(for: language)
        case .font: LocalizedText(zhHans: "字体", en: "Typography").value(for: language)
        case .bottomBar: LocalizedText(zhHans: "底栏", en: "Bottom bar").value(for: language)
        }
    }
}

/// Used by DIY and theme records: switch the component preview instead of
/// showing one fake full-theme mock.
struct ComponentPreviewView: View {
    @Environment(AppSettings.self) private var settings
    let scheme: BeautyScheme
    @State private var mode: ComponentPreviewMode = .bubble

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("", selection: $mode) {
                ForEach(ComponentPreviewMode.allCases) { item in
                    Text(item.title(settings.language)).tag(item)
                }
            }
            .pickerStyle(.segmented)

            switch mode {
            case .bubble:
                BubbleComponentPreview(scheme: scheme, animated: scheme.bubbleAnimation == true)
            case .navigation:
                NavigationBarComponentPreview(scheme: scheme, channel: scheme.channel)
            case .font:
                FontComponentPreview(scheme: scheme)
            case .bottomBar:
                BottomBarComponentPreview(scheme: scheme, channel: scheme.channel)
            }

            Text("这是组件级设计预览，不是目标 App 截图；修改 IPA 后需要重新处理并验证。")
                .font(.caption2)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
        }
        .padding(12)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }
}


/// Per-module built-in style presets. Applying one changes only the component
/// being edited (navigation/background or bottom bar), not a global theme.
enum ComponentStylePreset: String, CaseIterable, Identifiable {
    case iosNative, liquidGlass, cute, anime, minimal
    var id: String { rawValue }

    func title(_ language: AppLanguage) -> String {
        switch self {
        case .iosNative: LocalizedText(zhHans: "iOS 原生", en: "iOS native").value(for: language)
        case .liquidGlass: LocalizedText(zhHans: "Liquid Glass", en: "Liquid Glass").value(for: language)
        case .cute: LocalizedText(zhHans: "可爱萌系", en: "Cute").value(for: language)
        case .anime: LocalizedText(zhHans: "动漫个性", en: "Anime").value(for: language)
        case .minimal: LocalizedText(zhHans: "极简高级", en: "Minimal").value(for: language)
        }
    }

    func applyNavigation(to scheme: inout BeautyScheme) {
        switch self {
        case .iosNative:
            scheme.backgroundHex = "#F2F2F7"
            scheme.navigationHex = "#FFFFFF"
            scheme.fontHex = "#1C1C1E"
            scheme.glassMaterial = false
        case .liquidGlass:
            scheme.backgroundHex = "#EAF6FF"
            scheme.navigationHex = "#FFFFFF"
            scheme.glassMaterial = true
        case .cute:
            scheme.backgroundHex = "#FFF5F9"
            scheme.navigationHex = "#FFD1E3"
            scheme.glassMaterial = false
        case .anime:
            scheme.backgroundHex = "#FFF8F2"
            scheme.navigationHex = "#FFD166"
            scheme.glassMaterial = false
        case .minimal:
            scheme.backgroundHex = "#FFFFFF"
            scheme.navigationHex = "#F2F2F7"
            scheme.fontHex = "#1C1C1E"
            scheme.glassMaterial = false
        }
    }

    func applyBottomBar(to scheme: inout BeautyScheme) {
        switch self {
        case .iosNative:
            scheme.tabBarHex = "#FFFFFF"
            scheme.tabBarIconHex = "#8E8E93"
            scheme.tabBarSelectedHex = "#0A84FF"
            scheme.tabBarGlass = false
            scheme.tabBarHeight = 49
            scheme.tabBarSpacing = 0
            scheme.tabBarWidth = 1.0
        case .liquidGlass:
            scheme.tabBarHex = "#FFFFFF"
            scheme.tabBarIconHex = "#5A6B7A"
            scheme.tabBarSelectedHex = "#64D2FF"
            scheme.tabBarGlass = true
            scheme.tabBarHeight = 64
            scheme.tabBarSpacing = 4
            scheme.tabBarWidth = 0.9
        case .cute:
            scheme.tabBarHex = "#FFF5F9"
            scheme.tabBarIconHex = "#C48AA1"
            scheme.tabBarSelectedHex = "#FF6FA5"
            scheme.tabBarGlass = false
            scheme.tabBarHeight = 58
            scheme.tabBarSpacing = 6
            scheme.tabBarWidth = 0.94
        case .anime:
            scheme.tabBarHex = "#FFF8F2"
            scheme.tabBarIconHex = "#A06A6A"
            scheme.tabBarSelectedHex = "#FF6B6B"
            scheme.tabBarGlass = false
            scheme.tabBarHeight = 60
            scheme.tabBarSpacing = 2
            scheme.tabBarWidth = 0.96
        case .minimal:
            scheme.tabBarHex = "#FFFFFF"
            scheme.tabBarIconHex = "#8E8E93"
            scheme.tabBarSelectedHex = "#1C1C1E"
            scheme.tabBarGlass = false
            scheme.tabBarHeight = 48
            scheme.tabBarSpacing = 0
            scheme.tabBarWidth = 1.0
        }
    }
}
