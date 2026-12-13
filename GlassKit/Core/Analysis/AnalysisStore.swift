import Foundation
import Observation

/// Keeps the most recent analyses. The full IPA copy is managed by
/// `IPAAnalysisService`; this store only owns the report records.
@MainActor
@Observable
final class AnalysisStore {
    private(set) var analyses: [IPAAnalysis] = []
    private(set) var lastError: AppError?

    private let store: DataStore
    private let maximumCount = 3

    init(store: DataStore) {
        self.store = store
        reload()
    }

    var latest: IPAAnalysis? { analyses.first }

    func add(_ analysis: IPAAnalysis) {
        var copy = analyses
        copy.insert(analysis, at: 0)
        if copy.count > maximumCount {
            copy = Array(copy.prefix(maximumCount))
        }

        do {
            try store.save(copy, to: .ipaAnalyses)
            analyses = copy
            lastError = nil
        } catch let error as AppError {
            lastError = error
            AppLog.error("failed to persist analysis: \(error.localizedDescription)", category: "ipa")
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }

    func delete(id: UUID) {
        var copy = analyses
        copy.removeAll { $0.id == id }

        do {
            try store.save(copy, to: .ipaAnalyses)
            analyses = copy
            lastError = nil
        } catch let error as AppError {
            lastError = error
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }

    func reload() {
        do {
            analyses = try store.load([IPAAnalysis].self, from: .ipaAnalyses) ?? []
            lastError = nil
        } catch let error as AppError {
            lastError = error
            AppLog.error("failed to load analyses: \(error.localizedDescription)", category: "ipa")
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }
}
