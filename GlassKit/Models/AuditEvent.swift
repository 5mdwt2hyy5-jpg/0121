import Foundation

enum AuditEventKind: String, Codable, CaseIterable, Hashable {
    case schemeCreated
    case schemeUpdated
    case schemeDeleted
    case schemeDuplicated
    case pluginImported
    case pluginRemoved
    case pluginRejected
    case settingsChanged
    case backupExported
    case dataFileDeleted
    case schemeImported
    case assetImported
    case assetDeleted
    case ipaAnalyzed
    case pluginIndexImported
    case clientVerified
    case themeDetected
    case themeProcessed

    var titleKey: L10nKey {
        switch self {
        case .schemeCreated: .auditSchemeCreated
        case .schemeUpdated: .auditSchemeUpdated
        case .schemeDeleted: .auditSchemeDeleted
        case .schemeDuplicated: .auditSchemeDuplicated
        case .pluginImported: .auditPluginImported
        case .pluginRemoved: .auditPluginRemoved
        case .pluginRejected: .auditPluginRejected
        case .settingsChanged: .auditSettingsChanged
        case .backupExported: .auditBackupExported
        case .dataFileDeleted: .auditDataFileDeleted
        case .schemeImported: .auditSchemeImported
        case .assetImported: .auditAssetImported
        case .assetDeleted: .auditAssetDeleted
        case .ipaAnalyzed: .auditIPAAnalyzed
        case .pluginIndexImported: .auditPluginIndexImported
        case .clientVerified: .auditClientVerified
        case .themeDetected: .auditThemeDetected
        case .themeProcessed: .auditThemeProcessed
        }
    }

    /// Only operations that carry a real risk appear in the risk record list.
    var defaultRiskLevel: RiskLevel? {
        switch self {
        case .pluginImported: .medium
        case .pluginRejected: .medium
        case .pluginRemoved: .low
        case .dataFileDeleted: .medium
        case .ipaAnalyzed: .medium
        case .clientVerified: .medium
        case .themeDetected: .medium
        case .themeProcessed: .high
        case .schemeCreated, .schemeUpdated, .schemeDeleted, .schemeDuplicated,
             .settingsChanged, .backupExported, .schemeImported, .assetImported,
             .assetDeleted, .pluginIndexImported:
            nil
        }
    }
}

struct AuditEvent: Identifiable, Codable, Hashable {
    let id: UUID
    let kind: AuditEventKind
    let subject: String
    let date: Date
    let riskLevel: RiskLevel?

    init(
        id: UUID = UUID(),
        kind: AuditEventKind,
        subject: String,
        date: Date = Date(),
        riskLevel: RiskLevel? = nil
    ) {
        self.id = id
        self.kind = kind
        self.subject = subject
        self.date = date
        self.riskLevel = riskLevel ?? kind.defaultRiskLevel
    }
}
