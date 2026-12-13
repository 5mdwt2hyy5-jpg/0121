import Foundation

/// Stores each `StorageKey` as a pretty printed JSON file inside
/// Application Support/GlassKit. Writes are atomic.
final class JSONFileStore: DataStore {
    private let directory: URL
    private let fileManager: FileManager
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init(directory: URL, fileManager: FileManager = .default) throws {
        self.directory = directory
        self.fileManager = fileManager

        self.encoder = StoreCoding.makeEncoder()
        self.decoder = StoreCoding.makeDecoder()

        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            throw AppError.storageUnavailable(error.localizedDescription)
        }
    }

    static func applicationSupport(fileManager: FileManager = .default) throws -> JSONFileStore {
        guard let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            throw AppError.storageUnavailable("Application Support directory not found")
        }
        let directory = base.appendingPathComponent("GlassKit", isDirectory: true)
        return try JSONFileStore(directory: directory, fileManager: fileManager)
    }

    func load<T: Decodable>(_ type: T.Type, from key: StorageKey) throws -> T? {
        let url = fileURL(for: key)
        guard fileManager.fileExists(atPath: url.path) else { return nil }

        let data: Data
        do {
            data = try Data(contentsOf: url)
        } catch {
            throw AppError.fileAccessDenied(error.localizedDescription)
        }

        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw AppError.decodingFailed("\(key.fileName): \(error.localizedDescription)")
        }
    }

    func save<T: Encodable>(_ value: T, to key: StorageKey) throws {
        let data: Data
        do {
            data = try encoder.encode(value)
        } catch {
            throw AppError.encodingFailed("\(key.fileName): \(error.localizedDescription)")
        }

        do {
            try data.write(to: fileURL(for: key), options: .atomic)
        } catch {
            throw AppError.storageUnavailable(error.localizedDescription)
        }
    }

    func delete(_ key: StorageKey) throws {
        let url = fileURL(for: key)
        guard fileManager.fileExists(atPath: url.path) else { return }
        do {
            try fileManager.removeItem(at: url)
        } catch {
            throw AppError.fileAccessDenied(error.localizedDescription)
        }
    }

    func fileInfos() -> [StoredFileInfo] {
        StorageKey.allCases.compactMap { key in
            let url = fileURL(for: key)
            guard let attributes = try? fileManager.attributesOfItem(atPath: url.path),
                  let size = (attributes[.size] as? NSNumber)?.int64Value else {
                return nil
            }
            return StoredFileInfo(key: key, size: size)
        }
    }

    var locationDescription: String { directory.path }

    private func fileURL(for key: StorageKey) -> URL {
        directory.appendingPathComponent(key.fileName, isDirectory: false)
    }
}

/// Non persistent store used by tests and SwiftUI previews. It still encodes
/// and decodes values so Codable problems surface in tests.
final class InMemoryDataStore: DataStore {
    private var documents: [StorageKey: Data] = [:]
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder

    init() {
        self.encoder = StoreCoding.makeEncoder()
        self.decoder = StoreCoding.makeDecoder()
    }

    func load<T: Decodable>(_ type: T.Type, from key: StorageKey) throws -> T? {
        guard let data = documents[key] else { return nil }
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw AppError.decodingFailed("\(key.fileName): \(error.localizedDescription)")
        }
    }

    func save<T: Encodable>(_ value: T, to key: StorageKey) throws {
        do {
            documents[key] = try encoder.encode(value)
        } catch {
            throw AppError.encodingFailed("\(key.fileName): \(error.localizedDescription)")
        }
    }

    func delete(_ key: StorageKey) throws {
        documents[key] = nil
    }

    func fileInfos() -> [StoredFileInfo] {
        StorageKey.allCases.compactMap { key in
            guard let data = documents[key] else { return nil }
            return StoredFileInfo(key: key, size: Int64(data.count))
        }
    }

    var locationDescription: String { "In memory (not persisted)" }
}
