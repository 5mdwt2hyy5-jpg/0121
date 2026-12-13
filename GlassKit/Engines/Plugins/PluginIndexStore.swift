import Foundation
import Observation

/// Holds the most recently imported update index. The index is a local file the
/// user chose; GlassKit never downloads one and cannot verify its author.
@MainActor
@Observable
final class PluginIndexStore {
    struct StoredIndex: Codable {
        var index: PluginIndex
        var importedAt: Date
        var sourceFileName: String
    }

    private(set) var stored: StoredIndex?
    private(set) var lastError: AppError?

    private let store: DataStore

    init(store: DataStore) {
        self.store = store
        reload()
    }

    var index: PluginIndex? { stored?.index }

    func importIndex(from url: URL) throws {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess { url.stopAccessingSecurityScopedResource() }
        }

        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw AppError.fileAccessDenied(error.localizedDescription)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        let decoded: PluginIndex
        do {
            decoded = try decoder.decode(PluginIndex.self, from: data)
        } catch {
            throw AppError.invalidPluginManifest("index: \(error.localizedDescription)")
        }

        guard decoded.formatVersion >= 1, decoded.formatVersion <= PluginIndex.currentFormatVersion else {
            throw AppError.invalidPluginManifest("unsupported index version \(decoded.formatVersion)")
        }
        for entry in decoded.entries {
            guard !entry.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  SemanticVersion(entry.latestVersion) != nil else {
                throw AppError.invalidPluginManifest("invalid index entry '\(entry.id)'")
            }
        }

        let value = StoredIndex(index: decoded, importedAt: Date(), sourceFileName: url.lastPathComponent)

        do {
            try store.save(value, to: .pluginIndex)
            stored = value
            lastError = nil
        } catch let error as AppError {
            lastError = error
            throw error
        } catch {
            let wrapped = AppError.encodingFailed(error.localizedDescription)
            lastError = wrapped
            throw wrapped
        }
    }

    func remove() {
        do {
            try store.delete(.pluginIndex)
            stored = nil
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }

    func reload() {
        do {
            stored = try store.load(StoredIndex.self, from: .pluginIndex)
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }
}
