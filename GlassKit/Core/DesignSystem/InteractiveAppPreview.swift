import SwiftUI
import UIKit

/// Interactive per-app mock. It uses the theme's real bubbles, colours, fonts,
/// background and icon, but it is still a simulation inside this app: it never
/// changes WeChat, QQ or Douyin.
struct InteractiveAppPreview: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let channel: SocialChannel
    let scheme: BeautyScheme
    var scenario: BubbleScenario = .mixed
    var dark: Bool = false
    var animated: Bool = true
    var fullScreen: Bool = false
    var language: AppLanguage = .simplifiedChinese

    @State private var tabIndex = 0
    @State private var openedChat = false
    @State private var messages: [DemoMessage] = []
    @State private var draft = ""
    @State private var liked = false
    @State private var didLoad = false

    struct DemoMessage: Identifiable {
        let id = UUID()
        let text: String
        let incoming: Bool
    }

    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var primary: Color {
        scheme.primaryHex.flatMap(Color.init(hex:)) ?? scheme.accent.color
    }

    private var secondaryColor: Color {
        scheme.secondaryHex.flatMap(Color.init(hex:)) ?? primary.opacity(0.6)
    }

    private var pageBackground: Color {
        dark ? Color(red: 0.08, green: 0.09, blue: 0.11) : (scheme.backgroundHex.flatMap(Color.init(hex:)) ?? scheme.background.color)
    }

    private var surface: Color {
        dark ? Color.white.opacity(0.10) : Color.white
    }

    private var textColor: Color {
        dark ? Color.white : (scheme.fontHex.flatMap(Color.init(hex:)) ?? GlassTheme.Palette.textPrimary)
    }

    private var navigationColor: Color {
        scheme.navigationHex.flatMap(Color.init(hex:)) ?? primary.opacity(dark ? 0.30 : 0.16)
    }

    private var iconImage: UIImage? {
        scheme.iconAssetID.flatMap { container.assetLibrary.asset(id: $0) }.flatMap { container.assetLibrary.image(for: $0) }
    }

    private var backgroundImage: UIImage? {
        scheme.backgroundAssetID.flatMap { container.assetLibrary.asset(id: $0) }.flatMap { container.assetLibrary.image(for: $0) }
    }

    @ViewBuilder
    private var pageBackgroundView: some View {
        if let backgroundImage {
            Image(uiImage: backgroundImage)
                .resizable()
                .scaledToFill()
        } else {
            pageBackground
        }
    }

    private var tabs: [(String, String)] {
        switch channel {
        case .wechat:
            [(t("微信", "Chats"), "message.fill"), (t("通讯录", "Contacts"), "person.2"), (t("发现", "Discover"), "safari"), (t("我", "Me"), "person")]
        case .qq:
            [(t("消息", "Messages"), "bubble.left.and.bubble.right.fill"), (t("联系人", "Contacts"), "person.2"), (t("动态", "Feed"), "circle.grid.3x3"), (t("我的", "Me"), "person")]
        case .douyin:
            [(t("首页", "Home"), "house.fill"), (t("朋友", "Friends"), "person.2"), (t("消息", "Inbox"), "message"), (t("我", "Me"), "person")]
        case .custom:
            [(t("消息", "Messages"), "message"), (t("联系人", "Contacts"), "person.2"), (t("发现", "Discover"), "safari"), (t("我", "Me"), "person")]
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            content
            bottomBar
        }
        .background { pageBackgroundView }
        .clipShape(RoundedRectangle(cornerRadius: fullScreen ? 0 : 22, style: .continuous))
        .onAppear(perform: loadInitial)
        .onChange(of: channel) { _, _ in
            tabIndex = 0
            openedChat = false
            messages = initialMessages()
        }
    }

    // MARK: - Chrome

    private var topBar: some View {
        HStack(spacing: 8) {
            if openedChat {
                Button {
                    openedChat = false
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.caption.weight(.semibold))
                }
            }
            Text(headerTitle)
                .font(.system(size: 15 * scheme.fontScale, weight: .semibold, design: scheme.font.design))
                .lineLimit(1)
            Spacer()
            if !openedChat {
                Image(systemName: "magnifyingglass")
                Image(systemName: "ellipsis")
            } else {
                Image(systemName: "ellipsis")
            }
        }
        .font(.caption)
        .foregroundStyle(textColor.opacity(0.9))
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(navigationColor)
    }

    private var headerTitle: String {
        if openedChat { return t("聊天", "Chat") }
        if channel == .douyin { return t("推荐", "For you") }
        return channel.displayName.value(for: language)
    }

    @ViewBuilder
    private var content: some View {
        if channel == .douyin {
            douyinContent
        } else if openedChat {
            chatScreen
        } else if tabIndex == 0 {
            chatList
        } else {
            simplePage
        }
    }

    private var bottomBar: some View {
        HStack(spacing: 0) {
            ForEach(tabs.indices, id: \.self) { index in
                Button {
                    tabIndex = index
                    openedChat = false
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[index].1)
                            .font(.system(size: 17))
                        Text(tabs[index].0)
                            .font(.system(size: 10 * scheme.fontScale, design: scheme.font.design))
                    }
                    .foregroundStyle(index == tabIndex ? primary : textColor.opacity(0.45))
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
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

    // MARK: - WeChat / QQ

    private var chatList: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(conversations.indices, id: \.self) { index in
                    Button {
                        openedChat = true
                    } label: {
                        HStack(spacing: 12) {
                            avatar(index)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(conversations[index])
                                    .font(.system(size: 14 * scheme.fontScale, weight: .medium, design: scheme.font.design))
                                    .foregroundStyle(textColor)
                                Text(index == 0 ? t("这是一条主题预览消息", "A theme preview message") : t("点击查看聊天效果", "Tap to preview the chat"))
                                    .font(.caption)
                                    .foregroundStyle(textColor.opacity(0.55))
                                    .lineLimit(1)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 5) {
                                Text(t("现在", "Now"))
                                    .font(.caption2)
                                    .foregroundStyle(textColor.opacity(0.45))
                                if index == 0 {
                                    Circle().fill(primary).frame(width: 7, height: 7)
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 11)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider().opacity(0.5)
                }
            }
            .background(surface.opacity(dark ? 0.95 : 1.0))
        }
        .background { pageBackgroundView }
    }

    private var conversations: [String] {
        switch channel {
        case .qq: [t("群聊", "Group"), t("好友", "Friend"), t("文件助手", "File helper"), t("频道", "Channel")]
        case .douyin: []
        default: [t("聊天", "Chat"), t("文件传输助手", "File transfer"), t("家人", "Family"), t("朋友", "Friend")]
        }
    }

    @ViewBuilder
    private func avatar(_ index: Int) -> some View {
        if let iconImage {
            Image(uiImage: iconImage)
                .resizable()
                .scaledToFill()
                .frame(width: 42, height: 42)
                .clipShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(index % 2 == 0 ? primary.opacity(0.75) : secondaryColor.opacity(0.75))
                .frame(width: 42, height: 42)
                .overlay(
                    Image(systemName: channel == .qq ? "person.2.fill" : "person.fill")
                        .foregroundStyle(.white)
                )
        }
    }

    private var simplePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                if tabIndex == 3 {
                    HStack(spacing: 12) {
                        avatar(0)
                        VStack(alignment: .leading, spacing: 3) {
                            Text(scheme.trimmedName.isEmpty ? channel.displayName.value(for: language) : scheme.trimmedName)
                                .font(.subheadline.weight(.semibold))
                            Text(t("主题演示", "Theme demo"))
                                .font(.caption)
                                .foregroundStyle(textColor.opacity(0.55))
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(surface.opacity(0.9), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                } else {
                    Text(tabs[tabIndex].0)
                        .font(.headline)
                        .foregroundStyle(textColor)
                        .padding(.horizontal, 14)
                }
                VStack(spacing: 0) {
                    ForEach(0..<4, id: \.self) { index in
                        HStack {
                            Image(systemName: ["person.2", "safari", "person", "gearshape"][index])
                                .foregroundStyle(primary)
                                .frame(width: 26)
                            Text(t("页面内容", "Page item") + " \(index + 1)")
                                .font(.subheadline)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundStyle(textColor.opacity(0.35))
                        }
                        .foregroundStyle(textColor)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 13)
                        .background(surface.opacity(0.95))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .padding(.horizontal, 12)
            }
            .padding(.top, 14)
        }
        .background { pageBackgroundView }
    }

    private var chatScreen: some View {
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(messages) { message in
                            HStack(alignment: .bottom, spacing: 6) {
                                if message.incoming {
                                    bubbleAvatar(incoming: true)
                                    BubbleRenderer(text: message.text, scheme: scheme, incoming: true, animate: animated)
                                    Spacer(minLength: 34)
                                } else {
                                    Spacer(minLength: 34)
                                    BubbleRenderer(text: message.text, scheme: scheme, incoming: false, animate: animated)
                                    bubbleAvatar(incoming: false)
                                }
                            }
                            .id(message.id)
                        }
                    }
                    .padding(12)
                }
                .onChange(of: messages.count) { _, _ in
                    if let last = messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                    }
                }
            }

            HStack(spacing: 8) {
                TextField(t("输入消息…", "Message…"), text: $draft)
                    .textFieldStyle(.plain)
                    .font(.system(size: 12 * scheme.fontScale, design: scheme.font.design))
                    .foregroundStyle(textColor)
                Button {
                    send()
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .foregroundStyle(primary)
                }
                .buttonStyle(.plain)
                .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                scheme.glassMaterial == true
                    ? AnyShapeStyle(Material.ultraThinMaterial)
                    : AnyShapeStyle(surface.opacity(0.92)),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .padding(10)
        }
        .background { pageBackgroundView }
    }

    private func bubbleAvatar(incoming: Bool) -> some View {
        Circle()
            .fill((incoming ? secondaryColor : primary).opacity(0.85))
            .frame(width: 26, height: 26)
            .overlay(
                Image(systemName: incoming ? "person.fill" : "person")
                    .font(.caption2)
                    .foregroundStyle(.white)
            )
    }

    // MARK: - Douyin

    @ViewBuilder
    private var douyinContent: some View {
        if tabIndex == 0 {
            ZStack(alignment: .bottom) {
                LinearGradient(
                    colors: [primary.opacity(dark ? 0.55 : 0.85), secondaryColor.opacity(0.45), pageBackground],
                    startPoint: .top,
                    endPoint: .bottom
                )
                VStack(alignment: .leading, spacing: 5) {
                    Text("@\(scheme.trimmedName.isEmpty ? t("主题演示", "Theme demo") : scheme.trimmedName)")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text(t("主题背景、导航和按钮配色预览；抖音没有聊天气泡。",
                           "Preview of theme background, navigation and buttons; Douyin has no chat bubbles."))
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.9))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(14)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)

                VStack(spacing: 14) {
                    Button {
                        liked.toggle()
                    } label: {
                        VStack(spacing: 3) {
                            Image(systemName: liked ? "heart.fill" : "heart")
                                .foregroundStyle(liked ? Color.red : .white)
                            Text(liked ? t("已点赞", "Liked") : t("点赞", "Like"))
                                .font(.caption2)
                                .foregroundStyle(.white)
                        }
                    }
                    .buttonStyle(.plain)
                    feedAction("bubble.right.fill", t("评论", "Comment"))
                    feedAction("arrowshape.turn.up.right.fill", t("分享", "Share"))
                }
                .padding(.trailing, 14)
                .padding(.bottom, 26)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
            }
        } else {
            simplePage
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

    // MARK: - State

    private func loadInitial() {
        guard !didLoad else { return }
        didLoad = true
        messages = initialMessages()
    }

    private func initialMessages() -> [DemoMessage] {
        let short = [
            DemoMessage(text: t("在吗？", "You there?"), incoming: true),
            DemoMessage(text: t("在的。", "Yes."), incoming: false),
            DemoMessage(text: t("新消息", "New message"), incoming: true)
        ]
        let long = [
            DemoMessage(text: t("这是一条比较长的消息，用来检查文字换行时气泡是否仍然保持圆角、边距和方向正确。",
                               "This is a longer message used to check that the bubble keeps its corners, padding and direction when the text wraps."), incoming: true),
            DemoMessage(text: t("收到，长消息不会被拉伸变形。", "Got it; long messages do not stretch the bubble."), incoming: false)
        ]
        let multiline = [
            DemoMessage(text: "第一行\n第二行\n第三行", incoming: true),
            DemoMessage(text: t("多行文字与装饰保持间距。", "Multiline text keeps spacing from decorations."), incoming: false)
        ]
        let continuous = [
            DemoMessage(text: t("第一条", "First"), incoming: true),
            DemoMessage(text: t("第二条", "Second"), incoming: true),
            DemoMessage(text: t("第三条", "Third"), incoming: false),
            DemoMessage(text: t("第四条", "Fourth"), incoming: false),
            DemoMessage(text: t("第五条", "Fifth"), incoming: true)
        ]
        switch scenario {
        case .mixed: return short + long
        case .short: return short
        case .long: return long
        case .multiline: return multiline
        case .continuous: return continuous
        }
    }

    private func send() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        messages.append(DemoMessage(text: trimmed, incoming: false))
        draft = ""
    }
}
