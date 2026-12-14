import Foundation

enum DetectionStatus: String, Codable, CaseIterable, Hashable, Sendable {
    case satisfied
    case needsConfig
    case unsatisfied
    case researching
    case notApplicable
    case failed

    var isBlocking: Bool {
        self == .unsatisfied || self == .failed || self == .researching
    }

    func title(_ language: AppLanguage) -> String {
        let text: LocalizedText
        switch self {
        case .satisfied: text = LocalizedText(zhHans: "已满足", en: "Satisfied")
        case .needsConfig: text = LocalizedText(zhHans: "需要配置", en: "Needs setup")
        case .unsatisfied: text = LocalizedText(zhHans: "未满足", en: "Unsatisfied")
        case .researching: text = LocalizedText(zhHans: "研究中", en: "Researching")
        case .notApplicable: text = LocalizedText(zhHans: "不适用", en: "Not applicable")
        case .failed: text = LocalizedText(zhHans: "检测失败", en: "Check failed")
        }
        return text.value(for: language)
    }
}

enum AdaptationOperation: String, Codable, CaseIterable, Hashable, Sendable {
    case imageResourceReplacement
    case clientUITheme
    case assetsCarReplacement
    case dylibInjection

    func title(_ language: AppLanguage) -> String {
        let text: LocalizedText
        switch self {
        case .imageResourceReplacement: text = LocalizedText(zhHans: "图片资源替换", en: "Image resource replacement")
        case .clientUITheme: text = LocalizedText(zhHans: "客户端界面修改", en: "Client UI theming")
        case .assetsCarReplacement: text = LocalizedText(zhHans: "Assets.car 替换", en: "Assets.car replacement")
        case .dylibInjection: text = LocalizedText(zhHans: "动态库注入", en: "Dynamic library injection")
        }
        return text.value(for: language)
    }
}

struct AdaptationRule: Identifiable, Hashable, Sendable {
    let id: String
    let name: LocalizedText
    let ruleVersion: String
    let updatedAt: Date
    let operation: AdaptationOperation
    let requiresPlugin: Bool
    let pluginCapability: String?
    let requiredEntitlements: [String]
    let requiredAppGroups: [String]
    let verified: Bool
    let knownIssues: [LocalizedText]
    let alternatives: [LocalizedText]
}

enum AdaptationRuleCatalog {
    static let imageRule = AdaptationRule(
        id: "image-resource-v1",
        name: LocalizedText(zhHans: "图片资源替换", en: "Image resource replacement"),
        ruleVersion: "1.0",
        updatedAt: Date(timeIntervalSince1970: 1_766_000_000),
        operation: .imageResourceReplacement,
        requiresPlugin: false,
        pluginCapability: nil,
        requiredEntitlements: [],
        requiredAppGroups: [],
        verified: true,
        knownIssues: [
            LocalizedText(zhHans: "不会修改 Assets.car，桌面图标可能不变化。", en: "Assets.car is not modified, so the home-screen icon may not change."),
            LocalizedText(zhHans: "输出未签名，必须使用爱思重新签名。", en: "The output is unsigned and must be re-signed in 爱思."),
            LocalizedText(zhHans: "只改变图片资源，不改变客户端颜色、气泡或布局。", en: "Only image resources change; client colours, bubbles and layout do not.")
        ],
        alternatives: []
    )

    static func clientUIRule(for channel: SocialChannel) -> AdaptationRule {
        AdaptationRule(
            id: "client-ui-research-v1",
            name: LocalizedText(zhHans: "客户端界面修改（未验证）", en: "Client UI theming (unverified)"),
            ruleVersion: "0.1",
            updatedAt: Date(timeIntervalSince1970: 1_766_000_000),
            operation: .clientUITheme,
            requiresPlugin: true,
            pluginCapability: pluginCapability(for: channel),
            requiredEntitlements: [],
            requiredAppGroups: [],
            verified: false,
            knownIssues: [
                LocalizedText(zhHans: "没有经过验证的插件能证明可修改目标 App 的界面。", en: "No verified plugin proves it can change the target app's UI."),
                LocalizedText(zhHans: "导入证书或描述文件不等于获得目标 App 的 App Groups 或 Entitlements。", en: "Importing a certificate or profile does not grant the target app's App Groups or entitlements."),
                LocalizedText(zhHans: "iOS 不允许普通 App 修改其他 App 的沙盒或注入动态库。", en: "iOS does not let a normal app modify another app's sandbox or inject dylibs.")
            ],
            alternatives: [
                LocalizedText(zhHans: "保存并导出主题配置，等待受支持的插件或修改版客户端。", en: "Save and export the theme for a supported plugin or modified client."),
                LocalizedText(zhHans: "仅使用图片资源替换，功能范围见图片规则。", en: "Use image-only replacement; see the image rule for its limits.")
            ]
        )
    }

    static func pluginCapability(for channel: SocialChannel) -> String {
        switch channel {
        case .wechat: "wechat.appearance"
        case .qq: "qq.appearance"
        case .douyin: "douyin.appearance"
        case .custom: "custom.appearance"
        }
    }

    static func rule(for scheme: BeautyScheme) -> AdaptationRule {
        if hasImageResources(scheme) {
            return imageRule
        }
        return clientUIRule(for: scheme.channel)
    }

    static func hasImageResources(_ scheme: BeautyScheme) -> Bool {
        scheme.backgroundAssetID != nil
            || scheme.iconAssetID != nil
            || scheme.leftBubbleImageID != nil
            || scheme.rightBubbleImageID != nil
    }
}

enum ThemeSigningPath: String, Codable, CaseIterable, Identifiable, Hashable {
    case aiSi
    case ownCertificate

    var id: String { rawValue }

    var title: LocalizedText {
        switch self {
        case .aiSi: LocalizedText(zhHans: "爱思签名（推荐）", en: "爱思 signing (recommended)")
        case .ownCertificate: LocalizedText(zhHans: "自备证书与描述文件", en: "Own certificate & profile")
        }
    }
}

struct ThemeRequirement: Identifiable, Hashable {    let id: String
    let title: String
    let detail: String
    let required: Bool
}

struct DetectionItem: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let status: DetectionStatus
    let result: String
    let reason: String
    let requirement: String
    let solution: String?
    let alternative: String?
}

struct DetectionReport: Identifiable, Codable, Hashable {
    let id: UUID
    let createdAt: Date
    let themeName: String
    let style: ThemeStyle?
    let target: SocialChannel
    let ipaFileName: String?
    let ipaVersion: String?
    let bundleID: String?
    let iosVersion: String
    let themeVersion: String
    let ruleID: String
    let ruleVersion: String
    let operation: AdaptationOperation
    let items: [DetectionItem]
    let missing: [String]
    let capability: String
    let canProcess: Bool
    let canSign: Bool
}
