import Foundation

/// Copies the imported IPA into the app sandbox (so the original is preserved)
/// and runs the read-only inspector off the main thread. The copy is removed
/// when the record is deleted or rotated out.
struct IPAAnalysisService: Sendable {
    let directory: URL

    private let inspector = IPAInspector()

    init(directory: URL) {
        self.directory = directory
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    }

    static func defaultDirectory(fileManager: FileManager = .default) throws -> URL {
        guard let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            throw AppError.storageUnavailable("Application Support directory not found")
        }
        return base
            .appendingPathComponent("GlassKit", isDirectory: true)
            .appendingPathComponent("IPAs", isDirectory: true)
    }

    func analyze(fileURL: URL, systemVersion: String?) async throws -> IPAAnalysis {
        let directory = self.directory
        let inspector = self.inspector

        return try await Task.detached(priority: .userInitiated) {
            let fileManager = FileManager.default
            let didAccess = fileURL.startAccessingSecurityScopedResource()
            defer {
                if didAccess { fileURL.stopAccessingSecurityScopedResource() }
            }

            let storedName = "\(UUID().uuidString).ipa"
            let destination = directory.appendingPathComponent(storedName, isDirectory: false)

            do {
                try fileManager.copyItem(at: fileURL, to: destination)
            } catch {
                throw AppError.fileAccessDenied(error.localizedDescription)
            }

            do {
                let data = try Data(contentsOf: destination, options: .mappedIfSafe)
                return try inspector.analyze(
                    data: data,
                    fileName: fileURL.lastPathComponent,
                    storedFileName: storedName,
                    systemVersion: systemVersion
                )
            } catch {
                try? fileManager.removeItem(at: destination)
                throw error
            }
        }.value
    }

    func removeStoredFile(for analysis: IPAAnalysis) {
        guard let name = analysis.storedFileName else { return }
        try? FileManager.default.removeItem(at: directory.appendingPathComponent(name, isDirectory: false))
    }

    func storedFileURL(for analysis: IPAAnalysis) -> URL? {
        guard let name = analysis.storedFileName else { return nil }
        let url = directory.appendingPathComponent(name, isDirectory: false)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }
}
