import Foundation

/// One image entry found inside an IPA's app bundle.
struct IPAImageEntry: Identifiable, Hashable, Sendable {
    let path: String
    let byteCount: Int
    let pixelWidth: Int
    let pixelHeight: Int

    var id: String { path }
    var fileName: String { (path as NSString).lastPathComponent }
}

/// A whitelisted replacement. Only image files inside Payload/<App>.app are
/// accepted; the processor never edits Info.plist, binaries or Assets.car.
struct IPAMutation: Sendable {
    let path: String
    let data: Data
}

struct IPAProcessResult: Identifiable, Codable, Sendable {
    let id: UUID
    let sourceFileName: String
    let outputFileName: String
    let createdAt: Date
    let beforeSHA256: String
    let afterSHA256: String
    let bundleIdentifier: String?
    let version: String?
    let replacedPaths: [String]
    let removedSignatureFiles: [String]
    let entryCount: Int
    let warnings: [String]
    let outputURL: URL
}

enum IPAProcessError: LocalizedError, Equatable {
    case missingSource
    case sourceTooLarge(Int)
    case noMutations
    case unsupportedPath(String)
    case missingEntry(String)
    case invalidImage
    case invalidInfoPlist
    case writeFailed(String)

    var errorDescription: String? {
        switch self {
        case .missingSource: "找不到原始 IPA 副本"
        case .sourceTooLarge(let bytes): "IPA 超过处理上限（\(bytes / 1024 / 1024) MB）"
        case .noMutations: "没有选择要替换的资源"
        case .unsupportedPath(let path): "不允许修改该路径：\(path)"
        case .missingEntry(let path): "IPA 中不存在该文件：\(path)"
        case .invalidImage: "替换图片无法解码"
        case .invalidInfoPlist: "处理后 Info.plist 无法解析"
        case .writeFailed(let message): "写入失败：\(message)"
        }
    }
}
