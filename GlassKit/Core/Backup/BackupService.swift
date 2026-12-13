import Foundation

struct BackupPayload: Codable {
    static let currentFormatVersion = 1

    var formatVersion: Int
    var generatedAt: Date
    var appVersion: String
    var appBuild: String
    var settings: AppSettings.Snapshot
    var schemes: [BeautyScheme]
    var plugins: [PluginRecord]
    var auditEvents: [AuditEvent]
}

/// Writes a single JSON file containing every user owned record. Private keys
/// are not part of the app's storage yet, so the archive never contains them.
@MainActor
struct BackupService {
    let settings: AppSettings
    let schemes: BeautySchemeStore
    let plugins: PluginLibrary
    let auditLog: AuditLogStore
    let bundle: Bundle

    func writeBackup() throws -> URL {
        let payload = BackupPayload(
            formatVersion: BackupPayload.currentFormatVersion,
            generatedAt: Date(),
            appVersion: bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "unknown",
            appBuild: bundle.infoDictionary?["CFBundleVersion"] as? String ?? "unknown",
            settings: settings.snapshot,
            schemes: schemes.schemes,
            plugins: plugins.records,
            auditEvents: auditLog.events
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601

        let data: Data
        do {
            data = try encoder.encode(payload)
        } catch {
            throw AppError.encodingFailed(error.localizedDescription)
        }

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let fileName = "GlassKit-backup-\(formatter.string(from: Date())).json"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try data.write(to: url, options: .atomic)
        } catch {
            throw AppError.storageUnavailable(error.localizedDescription)
        }

        return url
    }
}
