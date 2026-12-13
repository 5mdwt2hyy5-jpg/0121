import Foundation

/// Errors surfaced to the UI. `errorDescription` is a technical, English
/// message intended for logs and diagnostics; the UI always pairs it with a
/// localized, human sentence from `L10n`.
enum AppError: Error, LocalizedError, Equatable {
    case storageUnavailable(String)
    case encodingFailed(String)
    case decodingFailed(String)
    case invalidPluginManifest(String)
    case fileAccessDenied(String)
    case unsupportedOperation(String)
    case invalidSchemeDocument(String)
    case invalidAsset(String)
    case pluginIntegrityMismatch(String)

    var errorDescription: String? {
        switch self {
        case .storageUnavailable(let detail):
            "Local storage is unavailable: \(detail)"
        case .encodingFailed(let detail):
            "Encoding failed: \(detail)"
        case .decodingFailed(let detail):
            "Decoding failed: \(detail)"
        case .invalidPluginManifest(let detail):
            "Invalid plugin manifest: \(detail)"
        case .fileAccessDenied(let detail):
            "File access denied: \(detail)"
        case .unsupportedOperation(let detail):
            "Unsupported operation: \(detail)"
        case .invalidSchemeDocument(let detail):
            "Invalid preset document: \(detail)"
        case .invalidAsset(let detail):
            "Invalid asset: \(detail)"
        case .pluginIntegrityMismatch(let detail):
            "Plugin integrity mismatch: \(detail)"
        }
    }
}
