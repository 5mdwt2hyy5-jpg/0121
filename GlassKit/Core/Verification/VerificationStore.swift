import Foundation
import Observation

/// Manual client verification records. GlassKit cannot inspect WeChat or QQ, so
/// these entries are explicitly user supplied and never used as an automatic
/// detection result.
@MainActor
@Observable
final class VerificationStore {
    private(set) var verifications: [ClientVerification] = []
    private(set) var lastError: AppError?

    private let store: DataStore

    init(store: DataStore) {
        self.store = store
        reload()
    }

    func verifications(for schemeID: UUID) -> [ClientVerification] {
        verifications
            .filter { $0.schemeID == schemeID }
            .sorted { $0.recordedAt > $1.recordedAt }
    }

    func add(_ verification: ClientVerification) {
        var copy = verifications
        copy.insert(verification, at: 0)
        if copy.count > 100 {
            copy = Array(copy.prefix(100))
        }

        do {
            try store.save(copy, to: .clientVerifications)
            verifications = copy
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }

    func delete(id: UUID) {
        var copy = verifications
        copy.removeAll { $0.id == id }

        do {
            try store.save(copy, to: .clientVerifications)
            verifications = copy
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }

    func reload() {
        do {
            verifications = try store.load([ClientVerification].self, from: .clientVerifications) ?? []
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }
}
