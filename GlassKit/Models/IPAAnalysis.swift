import Foundation

enum CheckStatus: String, Codable, CaseIterable, Hashable, Sendable {
    case passed
    case info
    case warning
    case failed

    var rank: Int {
        switch self {
        case .passed: 0
        case .info: 1
        case .warning: 2
        case .failed: 3
        }
    }

    var localizedTitle: LocalizedText {
        switch self {
        case .passed: LocalizedText(zhHans: "通过", en: "Passed")
        case .info: LocalizedText(zhHans: "信息", en: "Info")
        case .warning: LocalizedText(zhHans: "需注意", en: "Warning")
        case .failed: LocalizedText(zhHans: "未通过", en: "Failed")
        }
    }
}

/// One diagnostic line. Every field the spec asks for is present, so the UI
/// never has to invent a reason or a fix.
struct DiagnosticCheck: Identifiable, Codable, Hashable, Sendable {
    let id: String
    let title: LocalizedText
    let status: CheckStatus
    let finding: LocalizedText
    let missing: LocalizedText?
    let reason: LocalizedText?
    let solution: LocalizedText?
    let risk: RiskLevel?
}

struct IPAAnalysis: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    let fileName: String
    let fileSize: Int64
    let sha256: String
    let analyzedAt: Date
    let storedFileName: String?

    let bundleIdentifier: String?
    let version: String?
    let buildNumber: String?
    let minimumOS: String?
    let executableName: String?
    let architectures: [String]
    let isEncrypted: Bool
    let hasCodeSignature: Bool
    let dylibs: [String]
    let frameworks: [String]

    let profile: ProvisioningProfileSummary?
    let certificates: [CertificateSummary]
    let checks: [DiagnosticCheck]
    var hasAssetsCar: Bool? = nil
    var iconName: String? = nil

    var status: CheckStatus {
        if checks.contains(where: { $0.status == .failed }) { return .failed }
        if checks.contains(where: { $0.status == .warning }) { return .warning }
        return .passed
    }

    var failedCount: Int {
        checks.filter { $0.status == .failed }.count
    }

    var warningCount: Int {
        checks.filter { $0.status == .warning }.count
    }

    var passedCount: Int {
        checks.filter { $0.status == .passed }.count
    }
}
