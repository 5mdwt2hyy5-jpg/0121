import Foundation

enum CoverageStatus: String, Codable, Hashable {
    case covered
    case incompatible
    case missing

    var localizedTitle: LocalizedText {
        switch self {
        case .covered: LocalizedText(zhHans: "有插件覆盖", en: "Covered")
        case .incompatible: LocalizedText(zhHans: "插件不兼容", en: "Plugins incompatible")
        case .missing: LocalizedText(zhHans: "缺少插件", en: "No plugin")
        }
    }
}

struct AdaptationCandidate: Codable, Hashable, Identifiable {
    let pluginID: String
    let name: String
    let version: String
    let risk: RiskLevel
    let compatible: Bool

    var id: String { pluginID }
}

struct AreaCoverage: Codable, Hashable, Identifiable {
    let areaID: String
    let requiredCapability: String
    let status: CoverageStatus
    let candidates: [AdaptationCandidate]

    var id: String { areaID }

    var area: ClientAdaptationArea? {
        ClientAdaptationArea(rawValue: areaID)
    }

    var title: LocalizedText {
        area?.title ?? LocalizedText.zh(areaID)
    }
}

/// The portable result of an adaptation assessment. It is a plan, not a client
/// modification: it never contains code and says which capabilities a plugin
/// would have to provide.
struct AdaptationReport: Codable, Hashable {
    static let currentFormatVersion = 1

    let formatVersion: Int
    let generatedAt: Date
    let scheme: BeautyScheme
    let channel: SocialChannel
    let environment: RuntimeEnvironmentAssessment
    let areas: [AreaCoverage]
    let riskIDs: [String]
    let notes: LocalizedText
}

enum VerificationOutcome: String, Codable, CaseIterable, Identifiable {
    case notTested
    case works
    case partial
    case broken

    var id: String { rawValue }

    var localizedTitle: LocalizedText {
        switch self {
        case .notTested: LocalizedText(zhHans: "未验证", en: "Not tested")
        case .works: LocalizedText(zhHans: "正常", en: "Works")
        case .partial: LocalizedText(zhHans: "部分异常", en: "Partial")
        case .broken: LocalizedText(zhHans: "异常", en: "Broken")
        }
    }
}

/// A manual verification record. GlassKit cannot read the inside of WeChat or
/// QQ, so every value here was entered by the user and is labelled as such.
struct ClientVerification: Identifiable, Codable, Hashable {
    let id: UUID
    let schemeID: UUID
    let channel: SocialChannel
    let recordedAt: Date
    let note: String
    let outcomes: [String: VerificationOutcome]

    init(
        id: UUID = UUID(),
        schemeID: UUID,
        channel: SocialChannel,
        recordedAt: Date = Date(),
        note: String,
        outcomes: [String: VerificationOutcome]
    ) {
        self.id = id
        self.schemeID = schemeID
        self.channel = channel
        self.recordedAt = recordedAt
        self.note = note
        self.outcomes = outcomes
    }
}
