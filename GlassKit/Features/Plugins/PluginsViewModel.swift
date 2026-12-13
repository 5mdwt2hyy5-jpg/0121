import Foundation
import Observation

@MainActor
@Observable
final class PluginsViewModel {
    private let library: PluginLibrary
    private let engine: CompatibilityEngine
    private let auditLog: AuditLogStore
    private let deviceInfoProvider: DeviceInfoProvider
    private let indexStore: PluginIndexStore

    private(set) var importError: AppError?
    private(set) var indexError: AppError?
    private(set) var lastImportedName: String?

    init(
        library: PluginLibrary,
        engine: CompatibilityEngine,
        auditLog: AuditLogStore,
        deviceInfoProvider: DeviceInfoProvider,
        indexStore: PluginIndexStore
    ) {
        self.library = library
        self.engine = engine
        self.auditLog = auditLog
        self.deviceInfoProvider = deviceInfoProvider
        self.indexStore = indexStore
    }

    var records: [PluginRecord] { library.records }

    var dependencyAnalysis: PluginDependencyAnalysis {
        PluginDependencyAnalyzer.analyze(records: library.records)
    }

    var index: PluginIndex? { indexStore.index }
    var indexImportedAt: Date? { indexStore.stored?.importedAt }
    var indexSourceFileName: String? { indexStore.stored?.sourceFileName }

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

    func importPackage(from url: URL) -> Bool {
        do {
            let record = try library.importPackage(from: url)
            auditLog.record(.pluginImported, subject: "\(record.manifest.name) \(record.manifest.version)")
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

    func importIndex(from url: URL) -> Bool {
        do {
            try indexStore.importIndex(from: url)
            auditLog.record(.pluginIndexImported, subject: url.lastPathComponent)
            indexError = nil
            return true
        } catch let error as AppError {
            indexError = error
            return false
        } catch {
            indexError = .fileAccessDenied(error.localizedDescription)
            return false
        }
    }

    func updateStatus(for record: PluginRecord) -> PluginUpdateStatus {
        PluginUpdateEvaluator.status(for: record, index: index)
    }

    func packageURL(for record: PluginRecord) -> URL? {
        library.packageURL(for: record)
    }

    func packageSize(for record: PluginRecord) -> Int64? {
        library.packageSize(for: record)
    }

    func dependents(of record: PluginRecord) -> [String] {
        dependencyAnalysis.dependents(of: record.id)
    }

    func removePackage(_ record: PluginRecord) {
        do {
            try library.removePackage(id: record.id)
            auditLog.record(.pluginRemoved, subject: "\(record.manifest.name) package")
        } catch let error as AppError {
            importError = error
        } catch {
            importError = .storageUnavailable(error.localizedDescription)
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

    func clearIndexError() {
        indexError = nil
    }
}

struct PluginDependencyStatus: Identifiable {
    let dependency: PluginDependency
    let installed: PluginManifest?

    var id: String { dependency.id }
}
