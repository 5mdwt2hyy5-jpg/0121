import Foundation

/// The interface elements a third-party app can expose to GlassKit's editor.
/// Support is declared per adapter; nothing here is assumed to be universal.
enum BeautyCapability: String, CaseIterable, Codable, Identifiable, Hashable {
    case primaryColor
    case secondaryColor
    case navigationColor
    case backgroundColor
    case backgroundImage
    case bubbleColor
    case bubbleStyle
    case fontColor
    case fontSize
    case iconReplacement
    case buttonStyle
    case cornerRadius
    case opacity
    case glassMaterial
    case spacing

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .primaryColor: LocalizedText(zhHans: "主色调", en: "Primary colour")
        case .secondaryColor: LocalizedText(zhHans: "辅助色", en: "Secondary colour")
        case .navigationColor: LocalizedText(zhHans: "导航栏颜色", en: "Navigation colour")
        case .backgroundColor: LocalizedText(zhHans: "背景颜色", en: "Background colour")
        case .backgroundImage: LocalizedText(zhHans: "背景图片", en: "Background image")
        case .bubbleColor: LocalizedText(zhHans: "聊天气泡颜色", en: "Chat bubble colour")
        case .bubbleStyle: LocalizedText(zhHans: "聊天气泡样式", en: "Chat bubble style")
        case .fontColor: LocalizedText(zhHans: "字体颜色", en: "Text colour")
        case .fontSize: LocalizedText(zhHans: "字体大小", en: "Text size")
        case .iconReplacement: LocalizedText(zhHans: "图标与图片资源", en: "Icons and image assets")
        case .buttonStyle: LocalizedText(zhHans: "按钮样式", en: "Button style")
        case .cornerRadius: LocalizedText(zhHans: "圆角", en: "Corner radius")
        case .opacity: LocalizedText(zhHans: "透明度", en: "Opacity")
        case .glassMaterial: LocalizedText(zhHans: "毛玻璃 / Liquid Glass", en: "Glass material")
        case .spacing: LocalizedText(zhHans: "组件尺寸与间距", en: "Size and spacing")
        }
    }
}

enum RequirementLevel: String, Codable, Hashable, CaseIterable {
    case plugin
    case resign
    case entitlement
    case signingProfile
    case unsupported

    var localizedTitle: LocalizedText {
        switch self {
        case .plugin: LocalizedText(zhHans: "需要插件", en: "Plugin required")
        case .resign: LocalizedText(zhHans: "需要重签名", en: "Re-sign required")
        case .entitlement: LocalizedText(zhHans: "需要授权权限", en: "Entitlement required")
        case .signingProfile: LocalizedText(zhHans: "需要证书 / 描述文件", en: "Certificate / profile required")
        case .unsupported: LocalizedText(zhHans: "当前版本不支持", en: "Not supported")
        }
    }
}

struct CapabilityRequirement: Codable, Hashable {
    let level: RequirementLevel
    let detail: LocalizedText
    /// Manifest capability key a plugin would have to declare, when relevant.
    let pluginCapability: String?

    static func plugin(_ capability: String, _ detail: LocalizedText) -> CapabilityRequirement {
        CapabilityRequirement(level: .plugin, detail: detail, pluginCapability: capability)
    }

    static func resign(_ detail: LocalizedText) -> CapabilityRequirement {
        CapabilityRequirement(level: .resign, detail: detail, pluginCapability: nil)
    }

    static func unsupported(_ detail: LocalizedText) -> CapabilityRequirement {
        CapabilityRequirement(level: .unsupported, detail: detail, pluginCapability: nil)
    }
}
