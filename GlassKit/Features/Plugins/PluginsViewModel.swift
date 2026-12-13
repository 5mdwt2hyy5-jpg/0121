import Foundation
import Observation

@MainActor
@Observable
final class PluginsViewModel {
    private let library: PluginLibrary
    private let engine: CompatibilityEngine
    private let auditLog: AuditLogStore
    private let deviceInfoProvider: DeviceInfoProvider

    private(set) var importError: AppError?
    private(set) var lastImportedName: String?

    init(
        library: PluginLibrary,
        engine: CompatibilityEngine,
        auditLog: AuditLogStore,
        deviceInfoProvider: DeviceInfoProvider
    ) {
        self.library = library
        self.engine = engine
        self.auditLog = auditLog
        self.deviceInfoProvider = deviceInfoProvider
    }

    var records: [PluginRecord] { library.records }

    func importManifest(from url: URL) -> Bool {
        do {
            let record = try library.importManifest(from: url)
            auditLog.record(.pluginImported, subject: record.manifest.name)
            lastImportedName = record.manifest.name
            importError = nil
            return true
        } catch let error as AppError {
            importError = error
            auditLog.record(.pluginRejected, subject: url.lastPathComponent)
            return false
        } catch {
            importError = .fileAccessDenied(error.localizedDescription)
            auditLog.record(.pluginRejected, subject: url.lastPathComponent)
            return false
        }
    }

    func remove(_ record: PluginRecord) {
        do {
            try library.remove(id: record.id)
            auditLog.record(.pluginRemoved, subject: record.manifest.name)
            importError = nil
        } catch let error as AppError {
            importError = error
        } catch {
            importError = .storageUnavailable(error.localizedDescription)
        }
    }

    /// Client versions are unknown on iOS, so the engine reports warnings
    /// where it cannot prove compatibility.
    func compatibility(for record: PluginRecord) -> CompatibilityResult {
        let profile = deviceInfoProvider.current()
        guard let version = SemanticVersion(profile.systemVersion) else {
            return .notEvaluated
        }
        return engine.evaluateAll(
            manifest: record.manifest,
            systemVersion: version,
            installedPlugins: library.manifests,
            clientVersion: nil
        )
    }

    func dependencies(for record: PluginRecord) -> [PluginDependencyStatus] {
        record.manifest.dependencies.map { dependency in
            PluginDependencyStatus(
                dependency: dependency,
                installed: library.manifests.first { $0.id == dependency.id }
            )
        }
    }

    func clearImportError() {
        importError = nil
    }
}

struct PluginDependencyStatus: Identifiable {
    let dependency: PluginDependency
    let installed: PluginManifest?

    var id: String { dependency.id }
}
