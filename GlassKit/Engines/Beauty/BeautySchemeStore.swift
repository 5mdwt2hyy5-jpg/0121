import Foundation
import Observation

/// Local beauty presets. Every mutation is persisted before the in-memory
/// array changes, so a failed write never leaves the UI out of sync with disk.
@MainActor
@Observable
final class BeautySchemeStore {
    private(set) var schemes: [BeautyScheme] = []
    private(set) var lastError: AppError?

    private let store: DataStore

    init(store: DataStore) {
        self.store = store
        reload()
    }

    func schemes(for channel: SocialChannel) -> [BeautyScheme] {
        schemes
            .filter { $0.channel == channel }
            .sorted { $0.updatedAt > $1.updatedAt }
    }

    func scheme(id: UUID) -> BeautyScheme? {
        schemes.first { $0.id == id }
    }

    func contains(id: UUID) -> Bool {
        scheme(id: id) != nil
    }

    @discardableResult
    func create(_ scheme: BeautyScheme) throws -> BeautyScheme {
        var newScheme = scheme
        newScheme.name = scheme.trimmedName
        newScheme.createdAt = Date()
        newScheme.updatedAt = Date()

        var copy = schemes
        copy.append(newScheme)
        try persist(copy)
        schemes = copy
        return newScheme
    }

    @discardableResult
    func update(_ scheme: BeautyScheme) throws -> BeautyScheme {
        var updated = scheme
        updated.name = scheme.trimmedName
        updated.updatedAt = Date()

        var copy = schemes
        guard let index = copy.firstIndex(where: { $0.id == scheme.id }) else {
            throw AppError.unsupportedOperation("beauty preset \(scheme.id) not found")
        }
        copy[index] = updated
        try persist(copy)
        schemes = copy
        return updated
    }

    func delete(id: UUID) throws {
        var copy = schemes
        copy.removeAll { $0.id == id }
        try persist(copy)
        schemes = copy
    }

    @discardableResult
    func duplicate(id: UUID) throws -> BeautyScheme {
        guard let original = scheme(id: id) else {
            throw AppError.unsupportedOperation("beauty preset \(id) not found")
        }
        var copyOfScheme = original
        copyOfScheme.id = UUID()
        copyOfScheme.name = "\(original.trimmedName) 2"
        copyOfScheme.createdAt = Date()
        copyOfScheme.updatedAt = Date()

        var copy = schemes
        copy.append(copyOfScheme)
        try persist(copy)
        schemes = copy
        return copyOfScheme
    }

    func reload() {
        do {
            schemes = try store.load([BeautyScheme].self, from: .beautySchemes) ?? []
            lastError = nil
        } catch let error as AppError {
            lastError = error
            AppLog.error("failed to load beauty presets: \(error.localizedDescription)", category: "beauty")
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }

    private func persist(_ value: [BeautyScheme]) throws {
        do {
            try store.save(value, to: .beautySchemes)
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
