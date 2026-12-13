import Foundation
import Observation

/// Operation history. Every entry is produced by a real user action; nothing
/// is seeded or simulated.
@MainActor
@Observable
final class AuditLogStore {
    private(set) var events: [AuditEvent] = []
    private(set) var lastError: AppError?

    private let store: DataStore
    private let maximumCount = 500

    init(store: DataStore) {
        self.store = store
        load()
    }

    var riskEvents: [AuditEvent] {
        events.filter { $0.riskLevel != nil }
    }

    func record(
        _ kind: AuditEventKind,
        subject: String,
        riskLevel: RiskLevel? = nil,
        date: Date = Date()
    ) {
        let event = AuditEvent(kind: kind, subject: subject, date: date, riskLevel: riskLevel)
        events.insert(event, at: 0)
        if events.count > maximumCount {
            events = Array(events.prefix(maximumCount))
        }
        persist()
        AppLog.info("audit \(kind.rawValue): \(subject)", category: "audit")
    }

    func reload() {
        load()
    }

    private func load() {
        do {
            let stored = try store.load([AuditEvent].self, from: .auditEvents)
            events = stored ?? []
            lastError = nil
        } catch let error as AppError {
            lastError = error
            AppLog.error("failed to load audit events: \(error.localizedDescription)", category: "audit")
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }

    private func persist() {
        do {
            try store.save(events, to: .auditEvents)
            lastError = nil
        } catch let error as AppError {
            lastError = error
            AppLog.error("failed to persist audit events: \(error.localizedDescription)", category: "audit")
        } catch {
            lastError = .encodingFailed(error.localizedDescription)
        }
    }
}
