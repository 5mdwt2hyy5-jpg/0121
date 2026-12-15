import SwiftUI
import UIKit

/// Channel-specific app mock: WeChat/QQ chat with the theme's bubbles, or a
/// Douyin-style feed where chat bubbles do not apply. It is a preview rendered
/// from theme data, not a screenshot of a modified app.
struct AppInterfacePreview: View {
    @Environment(AppSettings.self) private var settings

    let channel: SocialChannel
    let scheme: BeautyScheme
    var scenario: BubbleScenario = .mixed
    var dark: Bool = false
    var animated: Bool = true

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var primary: Color {
        scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color
    }

    private var background: Color {
        dark ? Color(red: 0.08, green: 0.09, blue: 0.11) : (scheme.backgroundHex.flatMap(Color.init(hex:)) ?? scheme.background.color)
    }

    private var surface: Color {
        dark ? Color.white.opacity(0.10) : Color.white
    }

    private var textColor: Color {
        dark ? Color.white : (scheme.fontHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.textPrimary)
    }

    private var navigationColor: Color {
        scheme.navigationHex.flatMap(Color.init(hex:)) ?? primary.opacity(dark ? 0.28 : 0.16)
    }

    private var hasChat: Bool {
        channel != .douyin
    }

    private var tabLabels: [String] {
        switch channel {
        case .wechat: [t("微信", "Chats"), t("通讯录", "Contacts"), t("发现", "Discover"), t("我", "Me")]
        case .qq: [t("消息", "Messages"), t("联系人", "Contacts"), t("动态", "Feed"), t("我的", "Me")]
        case .douyin: [t("首页", "Home"), t("朋友", "Friends"), t("消息", "Inbox"), t("我", "Me")]
        case .custom: [t("消息", "Messages"), t("联系人", "Contacts"), t("发现", "Discover"), t("我", "Me")]
        }
    }

    private var tabSymbols: [String] {
        switch channel {
        case .wechat: ["message.fill", "person.2", "safari", "person"]
        case .qq: ["bubble.left.and.bubble.right.fill", "person.2", "circle.grid.3x3", "person"]
        case .douyin: ["house.fill", "person.2", "message", "person"]
        case .custom: ["message", "person.2", "safari", "person"]
        }
    }

    private var messages: [(String, Bool)] {
        let short: [(String, Bool)] = [
            (t("在吗？", "You there?"), true),
            (t("在的。", "Yes."), false),
            (t("晚上聊", "Talk tonight"), true)
        ]
        let long: [(String, Bool)] = [
            (t("这是一条比较长的消息，用来检查文字换行时气泡是否仍然保持圆角、边距和方向正确。",
               "This is a longer message used to check that the bubble keeps its corners, padding and direction when the text wraps."), true),
            (t("收到，长消息不会被拉伸变形。", "Got it; long messages do not stretch the bubble."), false)
        ]
        let multiline: [(String, Bool)] = [
            ("第一行\n第二行\n第三行", true),
            (t("多行文字与装饰保持间距。", "Multiline text keeps spacing from decorations."), false)
        ]
        let continuous: [(String, Bool)] = [
            (t("第一条", "First"), true),
            (t("第二条", "Second"), true),
            (t("第三条", "Third"), false),
            (t("第四条", "Fourth"), false),
            (t("第五条", "Fifth"), true)
        ]
        switch scenario {
        case .mixed: return short + long
        case .short: return short
        case .long: return long
        case .multiline: return multiline
        case .continuous: return continuous
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            if hasChat {
                chatBody
            } else {
                feedBody
            }
            bottomBar
        }
        .frame(height: 380)
        .background(background)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(dark ? Color.white.opacity(0.14) : Color.black.opacity(0.07), lineWidth: 0.5)
        )
    }

    private var topBar: some View {
        HStack(spacing: 8) {
            Text(channel.displayName.value(for: language))
                .font(.system(size: 15 * scheme.fontScale, weight: .semibold, design: scheme.font.design))
                .foregroundStyle(textColor)
            Spacer()
            Image(systemName: "magnifyingglass")
            Image(systemName: "ellipsis")
        }
        .font(.caption)
        .foregroundStyle(textColor.opacity(0.8))
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(navigationColor)
    }

    private var chatBody: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(messages.indices, id: \.self) { index in
                        HStack(alignment: .bottom, spacing: 6) {
                            if messages[index].1 {
                                BubbleRenderer(text: messages[index].0, scheme: scheme, incoming: true, animate: animated)
                                Spacer(minLength: 34)
                            } else {
                                Spacer(minLength: 34)
                                BubbleRenderer(text: messages[index].0, scheme: scheme, incoming: false, animate: animated)
                            }
                        }
                    }
                }
                .padding(12)
            }
            .scrollDisabled(true)

            HStack(spacing: 8) {
                Image(systemName: "plus.circle")
                Text(t("输入消息…", "Message…"))
                    .font(.system(size: 11 * scheme.fontScale, design: scheme.font.design))
                Spacer()
                Image(systemName: "arrow.up.circle.fill")
                    .foregroundStyle(primary)
            }
            .font(.caption)
            .foregroundStyle(textColor.opacity(0.55))
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                scheme.glassMaterial == true
                    ? AnyShapeStyle(Material.ultraThinMaterial)
                    : AnyShapeStyle(surface.opacity(0.9)),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .padding(10)
        }
    }

    private var feedBody: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [primary.opacity(dark ? 0.55 : 0.75), (scheme.secondaryHex.flatMap(Color.init(hex:)) ?? primary).opacity(0.35)],
                startPoint: .top,
                endPoint: .bottom
            )
            VStack(alignment: .leading, spacing: 6) {
                Text(t("短视频预览", "Short video preview"))
                    .font(.system(size: 20 * scheme.fontScale, weight: .bold, design: scheme.font.design))
                    .foregroundStyle(.white)
                Text(t("抖音没有聊天界面：这里展示主题的导航、按钮与视频页配色，气泡不适用。",
                       "Douyin has no chat UI: this shows the theme's navigation, buttons and feed colours; bubbles do not apply."))
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)

            VStack(spacing: 16) {
                feedAction("heart.fill", t("点赞", "Like"))
                feedAction("bubble.right.fill", t("评论", "Comment"))
                feedAction("arrowshape.turn.up.right.fill", t("分享", "Share"))
            }
            .padding(.trailing, 14)
            .padding(.bottom, 26)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }
    }

    private func feedAction(_ symbol: String, _ label: String) -> some View {
        VStack(spacing: 3) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(.white)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.9))
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(tabLabels.indices, id: \.self) { index in
                VStack(spacing: 4) {
                    Image(systemName: index < tabSymbols.count ? tabSymbols[index] : "circle")
                        .font(.system(size: 17))
                    Text(tabLabels[index])
                        .font(.system(size: 10 * scheme.fontScale))
                }
                .foregroundStyle(index == 0 ? primary : textColor.opacity(0.45))
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 9)
        .background(
            scheme.glassMaterial == true
                ? AnyShapeStyle(Material.ultraThinMaterial)
                : AnyShapeStyle(surface.opacity(0.94))
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(dark ? Color.white.opacity(0.10) : Color.black.opacity(0.06))
                .frame(height: 0.5)
        }
    }
}
