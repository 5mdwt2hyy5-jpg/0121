import Foundation
import Observation

/// Persisted user preferences. Mutations go through methods so every change is
/// written to disk and observable by SwiftUI.
@MainActor
@Observable
final class AppSettings {
    struct Snapshot: Codable, Equatable {
        var language: AppLanguage = .system
        var appearance: AppAppearance = .system
    }

    private(set) var snapshot: Snapshot
    private(set) var lastError: AppError?

    private let store: DataStore

    init(store: DataStore) {
        self.store = store
        self.snapshot = Snapshot()
        if let loaded = try? store.load(Snapshot.self, from: .settings) {
            snapshot = loaded
        }
    }

    var language: AppLanguage { snapshot.language }
    var appearance: AppAppearance { snapshot.appearance }

    var l10n: L10n { L10n(language: snapshot.language) }

    func setLanguage(_ language: AppLanguage) {
        update { $0.language = language }
    }

    func setAppearance(_ appearance: AppAppearance) {
        update { $0.appearance = appearance }
    }

    func reload() {
        if let loaded = try? store.load(Snapshot.self, from: .settings) {
            snapshot = loaded
        } else {
            snapshot = Snapshot()
        }
    }

    private func update(_ mutate: (inout Snapshot) -> Void) {
        var copy = snapshot
        mutate(&copy)
        guard copy != snapshot else { return }

        do {
            try store.save(copy, to: .settings)
            snapshot = copy
            lastError = nil
        } catch let error as AppError {
            lastError = error
            AppLog.error("failed to persist settings: \(error.localizedDescription)", category: "settings")
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }
}
