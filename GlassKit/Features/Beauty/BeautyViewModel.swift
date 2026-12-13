import Foundation
import Observation

@MainActor
@Observable
final class BeautyViewModel {
    enum SaveOutcome: Equatable {
        case created
        case updated
        case invalidName
        case failed
    }

    private let store: BeautySchemeStore
    private let auditLog: AuditLogStore

    private(set) var lastError: AppError?

    init(store: BeautySchemeStore, auditLog: AuditLogStore) {
        self.store = store
        self.auditLog = auditLog
    }

    var allSchemes: [BeautyScheme] { store.schemes }

    func schemes(for channel: SocialChannel) -> [BeautyScheme] {
        store.schemes(for: channel)
    }

    func save(_ draft: BeautyScheme) -> SaveOutcome {
        guard draft.isValid else { return .invalidName }

        let adapter = TargetAdapters.adapter(for: draft.channel)
        let sanitized = draft.sanitized(for: adapter)

        do {
            if store.contains(id: draft.id) {
                let updated = try store.update(sanitized)
                auditLog.record(.schemeUpdated, subject: updated.trimmedName)
                lastError = nil
                return .updated
            } else {
                let created = try store.create(sanitized)
                auditLog.record(.schemeCreated, subject: created.trimmedName)
                lastError = nil
                return .created
            }
        } catch let error as AppError {
            lastError = error
            return .failed
        } catch {
            lastError = .unsupportedOperation(error.localizedDescription)
            return .failed
        }
    }

    func duplicate(_ scheme: BeautyScheme) {
        do {
            let copy = try store.duplicate(id: scheme.id)
            auditLog.record(.schemeDuplicated, subject: copy.trimmedName)
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .unsupportedOperation(error.localizedDescription)
        }
    }

    func delete(_ scheme: BeautyScheme) {
        do {
            try store.delete(id: scheme.id)
            auditLog.record(.schemeDeleted, subject: scheme.trimmedName)
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .unsupportedOperation(error.localizedDescription)
        }
    }

    /// Adds presets decoded from an imported file. Returns how many were stored;
    /// identifiers were already remapped by the document service.
    @discardableResult
    func importSchemes(_ schemes: [BeautyScheme]) -> Int {
        var imported = 0
        for scheme in schemes {
            do {
                let created = try store.create(scheme)
                auditLog.record(.schemeImported, subject: created.trimmedName)
                imported += 1
            } catch let error as AppError {
                lastError = error
                break
            } catch {
                lastError = .unsupportedOperation(error.localizedDescription)
                break
            }
        }
        return imported
    }
}
