import Foundation
import Observation

/// Persists successful IPA processing results independently from theme records.
@MainActor
@Observable
final class IPAProcessRecordStore {
    private(set) var records: [IPAProcessResult] = []
    private(set) var lastError: AppError?

    private let store: DataStore
    private let maximumCount = 30

    init(store: DataStore) {
        self.store = store
        reload()
    }

    func add(_ result: IPAProcessResult) {
        var copy = records
        copy.removeAll { $0.id == result.id }
        copy.insert(result, at: 0)
        if copy.count > maximumCount { copy = Array(copy.prefix(maximumCount)) }
        do {
            try store.save(copy, to: .ipaProcessRecords)
            records = copy
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }

    func reload() {
        do {
            records = try store.load([IPAProcessResult].self, from: .ipaProcessRecords) ?? []
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }
}
