import CryptoKit
import Foundation
import Observation

/// Local plugin manifests and packages. Import is the only way data enters the
/// library: a package is read once, its payload digest is checked against the
/// manifest, and the file is stored untouched. Nothing is executed or injected.
@MainActor
@Observable
final class PluginLibrary {
    private(set) var records: [PluginRecord] = []
    private(set) var lastError: AppError?

    private let store: DataStore
    private let packageDirectory: URL
    private let fileManager: FileManager
    private let maximumPackageSize = 256 * 1024 * 1024

    init(store: DataStore, packageDirectory: URL? = nil, fileManager: FileManager = .default) {
        self.store = store
        self.fileManager = fileManager
        self.packageDirectory = packageDirectory
            ?? FileManager.default.temporaryDirectory.appendingPathComponent("GlassKitPackages", isDirectory: true)
        try? fileManager.createDirectory(at: self.packageDirectory, withIntermediateDirectories: true)
        reload()
    }

    var manifests: [PluginManifest] {
        records.map(\.manifest)
    }

    func record(id: String) -> PluginRecord? {
        records.first { $0.id == id }
    }

    // MARK: - Manifest import

    @discardableResult
    func importManifest(from url: URL) throws -> PluginRecord {
        let data = try readSecurityScopedData(at: url)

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

        try upsert(record)
        return record
    }

    // MARK: - Package import

    /// Package layout: `manifest.json` at the archive root plus an optional
    /// `payload/` directory. When the manifest declares a sha256 digest it is
    /// computed over the payload (sorted path + 0x00 + bytes + 0x00) and a
    /// mismatch rejects the import.
    @discardableResult
    func importPackage(from url: URL) throws -> PluginRecord {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess { url.stopAccessingSecurityScopedResource() }
        }

        let data: Data
        do {
            data = try Data(contentsOf: url, options: .mappedIfSafe)
        } catch {
            throw AppError.fileAccessDenied(error.localizedDescription)
        }

        guard data.count <= maximumPackageSize else {
            throw AppError.invalidPluginManifest("package exceeds the size limit")
        }

        let archive: ZipArchive
        do {
            archive = try ZipArchive(data: data)
        } catch {
            throw AppError.invalidPluginManifest("package is not a readable zip")
        }

        guard let manifestEntry = archive.entry(path: "manifest.json") else {
            throw AppError.invalidPluginManifest("package has no manifest.json")
        }

        let manifest: PluginManifest
        do {
            manifest = try JSONDecoder().decode(PluginManifest.self, from: archive.data(for: manifestEntry))
        } catch {
            throw AppError.invalidPluginManifest(error.localizedDescription)
        }

        let validated = try manifest.validated()

        let payloadEntries = archive.entries
            .filter { $0.path.hasPrefix("payload/") && !$0.path.hasSuffix("/") }
            .sorted { $0.path < $1.path }

        var payload: [(path: String, data: Data)] = []
        payload.reserveCapacity(payloadEntries.count)
        for entry in payloadEntries {
            payload.append((entry.path, try archive.data(for: entry)))
        }

        let computedDigest = Self.payloadDigest(payload)

        if validated.integrity.isDeclared {
            guard validated.integrity.algorithm.lowercased().contains("sha256") else {
                throw AppError.invalidPluginManifest("unsupported integrity algorithm")
            }
            let declared = Self.normaliseDigest(validated.integrity.digest)
            guard declared == computedDigest else {
                throw AppError.pluginIntegrityMismatch(
                    "declared \(declared.prefix(12))…, computed \(computedDigest.prefix(12))…"
                )
            }
        }

        let packageFileName = Self.packageFileName(for: validated)
        let destination = packageDirectory.appendingPathComponent(packageFileName, isDirectory: false)

        do {
            if fileManager.fileExists(atPath: destination.path) {
                try fileManager.removeItem(at: destination)
            }
            try fileManager.copyItem(at: url, to: destination)
        } catch {
            throw AppError.fileAccessDenied(error.localizedDescription)
        }

        let record = PluginRecord(
            manifest: validated,
            importedAt: Date(),
            sourceFileName: url.lastPathComponent,
            packageFileName: packageFileName,
            computedDigest: computedDigest,
            payloadFiles: payload.map(\.path),
            integrityVerified: validated.integrity.isDeclared ? true : nil
        )

        do {
            try upsert(record)
        } catch {
            try? fileManager.removeItem(at: destination)
            throw error
        }
        return record
    }

    // MARK: - Package files

    func packageURL(for record: PluginRecord) -> URL? {
        guard let name = record.packageFileName else { return nil }
        let url = packageDirectory.appendingPathComponent(name, isDirectory: false)
        return fileManager.fileExists(atPath: url.path) ? url : nil
    }

    func packageSize(for record: PluginRecord) -> Int64? {
        guard let url = packageURL(for: record),
              let attributes = try? fileManager.attributesOfItem(atPath: url.path),
              let size = (attributes[.size] as? NSNumber)?.int64Value else {
            return nil
        }
        return size
    }

    // MARK: - Removal

    func remove(id: String) throws {
        if let record = record(id: id), let url = packageURL(for: record) {
            try? fileManager.removeItem(at: url)
        }

        var copy = records
        copy.removeAll { $0.id == id }
        try persist(copy)
        records = copy
    }

    /// Deletes the package file but keeps the manifest record.
    func removePackage(id: String) throws {
        guard var record = record(id: id) else { return }

        if let url = packageURL(for: record) {
            try? fileManager.removeItem(at: url)
        }

        record.packageFileName = nil
        record.payloadFiles = []
        record.computedDigest = nil
        record.integrityVerified = nil

        var copy = records
        copy.removeAll { $0.id == id }
        copy.append(record)
        copy.sort { $0.manifest.name.localizedStandardCompare($1.manifest.name) == .orderedAscending }

        try persist(copy)
        records = copy
    }

    // MARK: - Persistence

    private func upsert(_ record: PluginRecord) throws {
        var copy = records
        let existing = copy.first { $0.id == record.id }

        if let existing, let existingPackage = packageURL(for: existing) {
            try? fileManager.removeItem(at: existingPackage)
        }

        copy.removeAll { $0.id == record.id }
        copy.append(record)
        copy.sort { $0.manifest.name.localizedStandardCompare($1.manifest.name) == .orderedAscending }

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

    // MARK: - Helpers

    private func readSecurityScopedData(at url: URL) throws -> Data {
        let didAccess = url.startAccessingSecurityScopedResource()
        defer {
            if didAccess { url.stopAccessingSecurityScopedResource() }
        }

        do {
            return try Data(contentsOf: url)
        } catch {
            throw AppError.fileAccessDenied(error.localizedDescription)
        }
    }

    static func payloadDigest(_ payload: [(path: String, data: Data)]) -> String {
        var hasher = SHA256()
        let separator = Data([0])

        for item in payload.sorted(by: { $0.path < $1.path }) {
            hasher.update(data: Data(item.path.utf8))
            hasher.update(data: separator)
            hasher.update(data: item.data)
            hasher.update(data: separator)
        }

        return hasher.finalize().map { String(format: "%02x", $0) }.joined()
    }

    static func normaliseDigest(_ digest: String) -> String {
        var value = digest.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if value.hasPrefix("sha256:") {
            value = String(value.dropFirst("sha256:".count))
        }
        return value.replacingOccurrences(of: " ", with: "")
    }

    private static func packageFileName(for manifest: PluginManifest) -> String {
        let safeID = manifest.id.replacingOccurrences(
            of: "[^A-Za-z0-9._-]",
            with: "-",
            options: .regularExpression
        )
        let safeVersion = manifest.version.replacingOccurrences(
            of: "[^A-Za-z0-9._-]",
            with: "-",
            options: .regularExpression
        )
        return "\(safeID)-\(safeVersion).glassplugin"
    }
}
