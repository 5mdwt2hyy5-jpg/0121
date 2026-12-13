import Foundation
import Observation

/// Local plugin manifests. Import is the only way a manifest enters the
/// library, and imported files are read once and never executed.
@MainActor
@Observable
final class PluginLibrary {
    private(set) var records: [PluginRecord] = []
    private(set) var lastError: AppError?

    private let store: DataStore

    init(store: DataStore) {
        self.store = store
        reload()
    }

    var manifests: [PluginManifest] {
        records.map(\.manifest)
    }

    func record(id: String) -> PluginRecord? {
        records.first { $0.id == id }
    }

    @discardableResult
    func importManifest(from url: URL) throws -> PluginRecord {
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

        let manifest: PluginManifest
        do {
            manifest = try JSONDecoder().decode(PluginManifest.self, from: data)
        } catch {
            throw AppError.invalidPluginManifest(error.localizedDescription)
        }

        let validated = try manifest.validated()

        let record = PluginRecord(
            manifest: validated,
            importedAt: Date(),
            sourceFileName: url.lastPathComponent
        )

        var copy = records.filter { $0.id != validated.id }
        copy.append(record)
        copy.sort { $0.manifest.name.localizedStandardCompare($1.manifest.name) == .orderedAscending }

        try persist(copy)
        records = copy
        return record
    }

    func remove(id: String) throws {
        var copy = records
        copy.removeAll { $0.id == id }
        try persist(copy)
        records = copy
    }

    func reload() {
        do {
            records = try store.load([PluginRecord].self, from: .plugins) ?? []
            lastError = nil
        } catch let error as AppError {
            lastError = error
            AppLog.error("failed to load plugins: \(error.localizedDescription)", category: "plugins")
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }

    private func persist(_ value: [PluginRecord]) throws {
        do {
            try store.save(value, to: .plugins)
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
}
