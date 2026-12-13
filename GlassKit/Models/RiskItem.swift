import Foundation

enum RiskLevel: String, Codable, CaseIterable, Identifiable, Hashable, Sendable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var rank: Int {
        switch self {
        case .low: 0
        case .medium: 1
        case .high: 2
        }
    }

    var localizedTitle: LocalizedText {
        switch self {
        case .low: LocalizedText(zhHans: "低风险", en: "Low risk")
        case .medium: LocalizedText(zhHans: "中风险", en: "Medium risk")
        case .high: LocalizedText(zhHans: "高风险", en: "High risk")
        }
    }
}

enum RiskCategory: String, Codable, CaseIterable, Hashable {
    case theme
    case ipa
    case plugin
    case client
    case signing
    case library

    var localizedTitle: LocalizedText {
        switch self {
        case .theme: LocalizedText(zhHans: "本地美化", en: "Local beauty")
        case .ipa: LocalizedText(zhHans: "IPA 文件", en: "IPA file")
        case .plugin: LocalizedText(zhHans: "插件", en: "Plugin")
        case .client: LocalizedText(zhHans: "客户端修改", en: "Client modification")
        case .signing: LocalizedText(zhHans: "签名", en: "Signing")
        case .library: LocalizedText(zhHans: "动态库", en: "Dynamic library")
        }
    }
}

/// A risk explanation shown in the risk library. This is reference content,
/// explicitly not a scan result.
struct RiskItem: Identifiable, Codable, Hashable {
    let id: String
    let level: RiskLevel
    let category: RiskCategory
    let title: LocalizedText
    let whatItIs: LocalizedText
    let consequences: LocalizedText
    let isRecoverable: Bool
    let recovery: LocalizedText
    let backupAdvice: LocalizedText
    let recommendedAction: LocalizedText
}
