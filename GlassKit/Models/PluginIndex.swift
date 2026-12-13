import Foundation

struct PluginIndexEntry: Codable, Hashable, Sendable {
    var id: String
    var latestVersion: String
    var withdrawn: Bool?
    var note: String?
}

/// A user imported update index. It is a local JSON file: GlassKit never
/// fetches an index from the network, and it cannot verify who produced it.
struct PluginIndex: Codable, Hashable, Sendable {
    static let currentFormatVersion = 1

    var formatVersion: Int
    var generatedAt: Date
    var sourceName: String?
    var entries: [PluginIndexEntry]
}

struct PluginUpdateStatus: Hashable, Sendable {
    let latestVersion: String?
    let isOutdated: Bool
    let isWithdrawn: Bool
    let note: String?

    static let unknown = PluginUpdateStatus(latestVersion: nil, isOutdated: false, isWithdrawn: false, note: nil)
}

enum PluginUpdateEvaluator {
    static func status(for record: PluginRecord, index: PluginIndex?) -> PluginUpdateStatus {
        guard let index,
              let entry = index.entries.first(where: { $0.id == record.manifest.id }) else {
            return .unknown
        }

        let current = SemanticVersion(record.manifest.version)
        let latest = SemanticVersion(entry.latestVersion)
        let outdated: Bool
        if let current, let latest {
            outdated = current < latest
        } else {
            outdated = false
        }

        return PluginUpdateStatus(
            latestVersion: entry.latestVersion,
            isOutdated: outdated,
            isWithdrawn: entry.withdrawn ?? false,
            note: entry.note
        )
    }
}
