import Foundation

/// Declares what one client can expose and what it takes to make a change real.
/// Requirements are static and honest: GlassKit cannot inject into any client,
/// so most capabilities need a user-supplied plugin, and resource replacement
/// needs a re-signed IPA.
protocol TargetAdapter: Sendable {
    var channel: SocialChannel { get }
    var supportedCapabilities: Set<BeautyCapability> { get }
    var notes: [LocalizedText] { get }
    var requirements: [BeautyCapability: CapabilityRequirement] { get }
}

extension TargetAdapter {
    func requirement(for capability: BeautyCapability) -> CapabilityRequirement {
        requirements[capability] ?? .unsupported(LocalizedText(
            zhHans: "该客户端没有公开的适配方式，本应用不提供此开关。",
            en: "This client has no known adaptation path, so This app does not offer this control."
        ))
    }

    var supportedList: [BeautyCapability] {
        BeautyCapability.allCases.filter { supportedCapabilities.contains($0) }
    }

    var unsupportedList: [BeautyCapability] {
        BeautyCapability.allCases.filter { !supportedCapabilities.contains($0) }
    }
}

private let pluginDetail = LocalizedText(
    zhHans: "需要你自行提供的、声明支持该客户端界面配置的插件。本应用无法验证插件是否真的实现了这项效果，也不会安装或注入插件。",
    en: "Requires a plugin you supply that declares support for this client's appearance. This app cannot verify the plugin implements it, and never installs or injects plugins."
)

private let resignDetail = LocalizedText(
    zhHans: "替换图标或图片资源会改变客户端文件，必须由你在合法授权下重新签名；本应用不修改、不签名、不安装客户端。",
    en: "Replacing icons or image assets changes client files and requires you to re-sign the app under your own authorisation; This app does not modify, sign or install the client."
)

struct WeChatAdapter: TargetAdapter {
    let channel: SocialChannel = .wechat
    let supportedCapabilities: Set<BeautyCapability> = Set(BeautyCapability.allCases)

    let notes: [LocalizedText] = [
        LocalizedText(zhHans: "微信的界面资源属于客户端私有实现，实际生效依赖受支持的插件或修改版客户端。", en: "WeChat's UI is a private implementation; applying changes depends on a supported plugin or a modified client."),
        LocalizedText(zhHans: "本应用只能保存主题并提供预览，不会修改微信。", en: "This app only stores themes and renders previews; it never modifies WeChat.")
    ]

    let requirements: [BeautyCapability: CapabilityRequirement] = [
        .primaryColor: .plugin("wechat.appearance", pluginDetail),
        .secondaryColor: .plugin("wechat.appearance", pluginDetail),
        .navigationColor: .plugin("wechat.appearance", pluginDetail),
        .backgroundColor: .plugin("wechat.appearance", pluginDetail),
        .backgroundImage: .plugin("wechat.background", pluginDetail),
        .bubbleColor: .plugin("wechat.chat", pluginDetail),
        .bubbleStyle: .plugin("wechat.chat", pluginDetail),
        .fontColor: .plugin("wechat.appearance", pluginDetail),
        .fontSize: .plugin("wechat.appearance", pluginDetail),
        .iconReplacement: .resign(resignDetail),
        .buttonStyle: .plugin("wechat.appearance", pluginDetail),
        .cornerRadius: .plugin("wechat.appearance", pluginDetail),
        .opacity: .plugin("wechat.appearance", pluginDetail),
        .glassMaterial: .plugin("wechat.glass", pluginDetail),
        .spacing: .plugin("wechat.layout", pluginDetail)
    ]
}

struct QQAdapter: TargetAdapter {
    let channel: SocialChannel = .qq
    let supportedCapabilities: Set<BeautyCapability> = [
        .primaryColor, .secondaryColor, .navigationColor, .backgroundColor, .backgroundImage,
        .bubbleColor, .bubbleStyle, .fontColor, .fontSize, .iconReplacement, .buttonStyle,
        .cornerRadius, .opacity, .spacing
    ]

    let notes: [LocalizedText] = [
        LocalizedText(zhHans: "QQ 的界面配置同样需要受支持的插件；本应用不提供客户端修改能力。", en: "QQ appearance changes also need a supported plugin; This app has no client modification capability."),
        LocalizedText(zhHans: "QQ 没有公开的毛玻璃接口，因此不提供该开关。", en: "QQ exposes no public glass-material hook, so that control is not offered.")
    ]

    let requirements: [BeautyCapability: CapabilityRequirement] = [
        .primaryColor: .plugin("qq.appearance", pluginDetail),
        .secondaryColor: .plugin("qq.appearance", pluginDetail),
        .navigationColor: .plugin("qq.appearance", pluginDetail),
        .backgroundColor: .plugin("qq.appearance", pluginDetail),
        .backgroundImage: .plugin("qq.background", pluginDetail),
        .bubbleColor: .plugin("qq.chat", pluginDetail),
        .bubbleStyle: .plugin("qq.chat", pluginDetail),
        .fontColor: .plugin("qq.appearance", pluginDetail),
        .fontSize: .plugin("qq.appearance", pluginDetail),
        .iconReplacement: .resign(resignDetail),
        .buttonStyle: .plugin("qq.appearance", pluginDetail),
        .cornerRadius: .plugin("qq.appearance", pluginDetail),
        .opacity: .plugin("qq.appearance", pluginDetail),
        .spacing: .plugin("qq.layout", pluginDetail),
        .glassMaterial: .unsupported(LocalizedText(zhHans: "QQ 没有公开的毛玻璃接口，无法通过主题配置实现。", en: "QQ has no public glass-material API; a theme cannot produce it."))
    ]
}

struct DouyinAdapter: TargetAdapter {
    let channel: SocialChannel = .douyin
    let supportedCapabilities: Set<BeautyCapability> = [
        .primaryColor, .secondaryColor, .navigationColor, .backgroundColor,
        .fontColor, .fontSize, .cornerRadius, .opacity, .backgroundImage, .iconReplacement
    ]

    let notes: [LocalizedText] = [
        LocalizedText(zhHans: "抖音没有公开的界面适配方案；当前只保存主题与预览，不承诺能在客户端生效。", en: "Douyin has no public appearance adaptation; GlassKit only stores the theme and previews it, with no promise it applies."),
        LocalizedText(zhHans: "抖音没有聊天界面，因此不提供气泡相关开关。", en: "Douyin has no chat UI, so bubble controls are not offered.")
    ]

    let requirements: [BeautyCapability: CapabilityRequirement] = [
        .primaryColor: .plugin("douyin.appearance", pluginDetail),
        .secondaryColor: .plugin("douyin.appearance", pluginDetail),
        .navigationColor: .plugin("douyin.appearance", pluginDetail),
        .backgroundColor: .plugin("douyin.appearance", pluginDetail),
        .backgroundImage: .plugin("douyin.background", pluginDetail),
        .fontColor: .plugin("douyin.appearance", pluginDetail),
        .fontSize: .plugin("douyin.appearance", pluginDetail),
        .iconReplacement: .resign(resignDetail),
        .cornerRadius: .plugin("douyin.appearance", pluginDetail),
        .opacity: .plugin("douyin.appearance", pluginDetail),
        .bubbleColor: .unsupported(LocalizedText(zhHans: "抖音没有聊天界面，气泡设置不适用。", en: "Douyin has no chat UI, so bubbles do not apply.")),
        .bubbleStyle: .unsupported(LocalizedText(zhHans: "抖音没有聊天界面，气泡设置不适用。", en: "Douyin has no chat UI, so bubbles do not apply.")),
        .buttonStyle: .unsupported(LocalizedText(zhHans: "抖音没有公开的按钮样式适配。", en: "Douyin exposes no public button-style adaptation.")),
        .glassMaterial: .unsupported(LocalizedText(zhHans: "抖音没有公开的毛玻璃接口。", en: "Douyin has no public glass-material API.")),
        .spacing: .unsupported(LocalizedText(zhHans: "抖音的布局尺寸没有公开适配方式。", en: "Douyin layout metrics have no public adaptation path."))
    ]
}

struct CustomAdapter: TargetAdapter {
    let channel: SocialChannel = .custom
    let supportedCapabilities: Set<BeautyCapability> = Set(BeautyCapability.allCases).subtracting([.glassMaterial])

    let notes: [LocalizedText] = [
        LocalizedText(zhHans: "自定义 App 没有可验证的适配信息，所有效果都只保存配置与预览；实际应用仍需你自行确认目标 App 的支持方式。", en: "A custom app has no verifiable adaptation data. Every effect is configuration and preview only; applying it depends on your own confirmation of what the target supports."),
        LocalizedText(zhHans: "本应用不会注入、修改或签名任何第三方 App。", en: "This app never injects into, modifies or signs a third-party app.")
    ]

    let requirements: [BeautyCapability: CapabilityRequirement] = [
        .primaryColor: .plugin("custom.appearance", pluginDetail),
        .secondaryColor: .plugin("custom.appearance", pluginDetail),
        .navigationColor: .plugin("custom.appearance", pluginDetail),
        .backgroundColor: .plugin("custom.appearance", pluginDetail),
        .backgroundImage: .plugin("custom.background", pluginDetail),
        .bubbleColor: .plugin("custom.chat", pluginDetail),
        .bubbleStyle: .plugin("custom.chat", pluginDetail),
        .fontColor: .plugin("custom.appearance", pluginDetail),
        .fontSize: .plugin("custom.appearance", pluginDetail),
        .iconReplacement: .resign(resignDetail),
        .buttonStyle: .plugin("custom.appearance", pluginDetail),
        .cornerRadius: .plugin("custom.appearance", pluginDetail),
        .opacity: .plugin("custom.appearance", pluginDetail),
        .spacing: .plugin("custom.layout", pluginDetail),
        .glassMaterial: .unsupported(LocalizedText(zhHans: "自定义 App 没有可验证的 Liquid Glass 适配方式。", en: "No verifiable Liquid Glass hook exists for a custom app."))
    ]
}

enum TargetAdapters {
    static let all: [any TargetAdapter] = [WeChatAdapter(), QQAdapter(), DouyinAdapter(), CustomAdapter()]

    static func adapter(for channel: SocialChannel) -> any TargetAdapter {
        all.first { $0.channel == channel } ?? WeChatAdapter()
    }
}

extension BeautyScheme {
    /// Removes values the target cannot expose, so a theme never carries
    /// switches that would be meaningless for that app.
    func sanitized(for adapter: any TargetAdapter) -> BeautyScheme {
        var copy = self
        let supported = adapter.supportedCapabilities

        if !supported.contains(.primaryColor) { copy.primaryHex = nil }
        if !supported.contains(.secondaryColor) { copy.secondaryHex = nil }
        if !supported.contains(.navigationColor) { copy.navigationHex = nil }
        if !supported.contains(.backgroundColor) { copy.backgroundHex = nil }
        if !supported.contains(.backgroundImage) { copy.backgroundAssetID = nil; copy.leftBubbleImageID = nil; copy.rightBubbleImageID = nil; copy.bubbleImageInset = nil }
        if !supported.contains(.bubbleColor) { copy.bubbleHex = nil; copy.leftBubbleHex = nil; copy.rightBubbleHex = nil }
        if !supported.contains(.bubbleStyle) {
            copy.bubbleStyle = nil
            copy.leftBubbleStyle = nil
            copy.rightBubbleStyle = nil
            copy.leftBubbleShape = nil
            copy.rightBubbleShape = nil
            copy.leftDecoration = nil
            copy.rightDecoration = nil
            copy.leftDecorations = nil
            copy.rightDecorations = nil
            copy.leftBubbleFontHex = nil
            copy.rightBubbleFontHex = nil
            copy.bubbleBorderWidth = nil
            copy.bubbleBorderHex = nil
            copy.bubbleShadow = nil
            copy.bubbleAnimation = nil
            copy.bubbleGradient = nil
            copy.bubbleTextInset = nil
        }
        if !supported.contains(.fontColor) { copy.fontHex = nil }
        if !supported.contains(.fontSize) { copy.fontScale = BeautyScheme.defaultFontScale }
        if !supported.contains(.iconReplacement) { copy.iconAssetID = nil }
        if !supported.contains(.buttonStyle) { copy.buttonStyle = nil }
        if !supported.contains(.cornerRadius) { copy.cornerRadius = BeautyScheme.defaultCornerRadius }
        if !supported.contains(.opacity) { copy.opacity = nil }
        if !supported.contains(.glassMaterial) { copy.glassMaterial = nil }
        if !supported.contains(.spacing) { copy.spacing = nil; copy.tabBarHeight = nil; copy.tabBarSpacing = nil; copy.tabBarWidth = nil }
        if !supported.contains(.navigationColor) { copy.tabBarHex = nil; copy.tabBarIconHex = nil; copy.tabBarSelectedHex = nil }
        if !supported.contains(.glassMaterial) { copy.tabBarGlass = nil }

        return copy
    }
}
