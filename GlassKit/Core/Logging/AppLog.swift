import Foundation
import OSLog

/// Thin wrapper around `os.Logger`. User visible history is kept separately in
/// `AuditLogStore` so logs never need to be parsed for the UI.
enum AppLog {
    private static let subsystem = "com.glasskit.app"

    private static func logger(_ category: String) -> Logger {
        Logger(subsystem: subsystem, category: category)
    }

    static func debug(_ message: String, category: String = "app") {
        logger(category).debug("\(message, privacy: .public)")
    }

    static func info(_ message: String, category: String = "app") {
        logger(category).info("\(message, privacy: .public)")
    }

    static func warning(_ message: String, category: String = "app") {
        logger(category).warning("\(message, privacy: .public)")
    }

    static func error(_ message: String, category: String = "app") {
        logger(category).error("\(message, privacy: .public)")
    }
}
