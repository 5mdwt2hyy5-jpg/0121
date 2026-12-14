import Foundation
import Observation

@MainActor
@Observable
final class DetectionReportStore {
    private(set) var reports: [DetectionReport] = []
    private(set) var lastError: AppError?

    private let store: DataStore
    private let maximumCount = 30

    init(store: DataStore) {
        self.store = store
        reload()
    }

    func add(_ report: DetectionReport) {
        var copy = reports
        copy.insert(report, at: 0)
        if copy.count > maximumCount {
            copy = Array(copy.prefix(maximumCount))
        }
        do {
            try store.save(copy, to: .detectionReports)
            reports = copy
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }

    func delete(id: UUID) {
        var copy = reports
        copy.removeAll { $0.id == id }
        do {
            try store.save(copy, to: .detectionReports)
            reports = copy
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }

    func reload() {
        do {
            reports = try store.load([DetectionReport].self, from: .detectionReports) ?? []
            lastError = nil
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }
}
