import CryptoKit
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// Read-only IPA resource inventory plus a strictly whitelisted repack step.
/// The output is always unsigned: `_CodeSignature` and `embedded.mobileprovision`
/// are removed because altering the bundle invalidates them. Signing is done by
/// the user in 爱思, never here.
struct IPAProcessingService: Sendable {
    let outputDirectory: URL

    static let maximumSourceBytes = 300 * 1024 * 1024
    static let maximumImageBytes = 10 * 1024 * 1024
    static let maximumMutations = 20

    init(outputDirectory: URL) {
        self.outputDirectory = outputDirectory
        try? FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)
    }

    static func defaultDirectory(fileManager: FileManager = .default) throws -> URL {
        guard let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            throw AppError.storageUnavailable("Application Support directory not found")
        }
        return base
            .appendingPathComponent("GlassKit", isDirectory: true)
            .appendingPathComponent("Processed", isDirectory: true)
    }

    // MARK: - Inventory

    func inventory(sourceURL: URL) async throws -> [IPAImageEntry] {
        try await Task.detached(priority: .userInitiated) {
            let data = try Data(contentsOf: sourceURL, options: .mappedIfSafe)
            guard data.count <= Self.maximumSourceBytes else {
                throw IPAProcessError.sourceTooLarge(data.count)
            }
            let archive = try ZipArchive(data: data)
            var result: [IPAImageEntry] = []

            for entry in archive.entries where Self.isWhitelistedImagePath(entry.path) {
                var width = 0
                var height = 0
                if entry.uncompressedSize <= Self.maximumImageBytes,
                   let imageData = try? archive.data(for: entry, limit: Self.maximumImageBytes),
                   let source = CGImageSourceCreateWithData(imageData as CFData, nil),
                   let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any] {
                    width = properties[kCGImagePropertyPixelWidth] as? Int ?? 0
                    height = properties[kCGImagePropertyPixelHeight] as? Int ?? 0
                }
                result.append(IPAImageEntry(
                    path: entry.path,
                    byteCount: entry.uncompressedSize,
                    pixelWidth: width,
                    pixelHeight: height
                ))
            }

            return result
                .sorted {
                    if $0.fileName.hasPrefix("AppIcon") != $1.fileName.hasPrefix("AppIcon") {
                        return $0.fileName.hasPrefix("AppIcon")
                    }
                    return $0.path < $1.path
                }
                .prefix(200)
                .map { $0 }
        }.value
    }

    // MARK: - Process

    func process(sourceURL: URL, mutations: [IPAMutation]) async throws -> IPAProcessResult {
        try await Task.detached(priority: .userInitiated) {
            guard !mutations.isEmpty else { throw IPAProcessError.noMutations }
            guard mutations.count <= Self.maximumMutations else {
                throw IPAProcessError.unsupportedPath("一次最多替换 \(Self.maximumMutations) 个文件")
            }

            let sourceData = try Data(contentsOf: sourceURL, options: .mappedIfSafe)
            guard sourceData.count <= Self.maximumSourceBytes else {
                throw IPAProcessError.sourceTooLarge(sourceData.count)
            }

            let archive = try ZipArchive(data: sourceData)
            let existing = Set(archive.entries.map(\.path))

            for mutation in mutations {
                guard Self.isWhitelistedImagePath(mutation.path) else {
                    throw IPAProcessError.unsupportedPath(mutation.path)
                }
                guard existing.contains(mutation.path) else {
                    throw IPAProcessError.missingEntry(mutation.path)
                }
                guard mutation.data.count <= Self.maximumImageBytes else {
                    throw IPAProcessError.invalidImage
                }
                guard !mutation.data.isEmpty else { throw IPAProcessError.invalidImage }
            }

            let mutationsByPath = Dictionary(uniqueKeysWithValues: mutations.map { ($0.path, $0.data) })
            var entries: [ZipWriter.Entry] = []
            var removedSignature: [String] = []
            var replaced: [String] = []
            let now = Date()

            for entry in archive.entries {
                if Self.isSignaturePath(entry.path) {
                    removedSignature.append(entry.path)
                    continue
                }
                if entry.path.hasSuffix("/") { continue }

                let raw = try archive.data(for: entry)
                var output = raw
                if let replacement = mutationsByPath[entry.path] {
                    guard let resized = Self.resizeToMatch(replacement: replacement, original: raw) else {
                        throw IPAProcessError.invalidImage
                    }
                    output = resized
                    replaced.append(entry.path)
                }
                entries.append(ZipWriter.Entry(path: entry.path, data: output, modificationDate: now))
            }

            let packaged = ZipWriter.archive(entries: entries)
            let outputName = "GlassKit-processed-\(UUID().uuidString).ipa"
            let outputURL = self.outputDirectory.appendingPathComponent(outputName, isDirectory: false)
            do {
                try packaged.write(to: outputURL, options: .atomic)
            } catch {
                throw IPAProcessError.writeFailed(error.localizedDescription)
            }

            let info = try Self.readInfo(from: entries)
            return IPAProcessResult(
                id: UUID(),
                sourceFileName: sourceURL.lastPathComponent,
                outputFileName: outputName,
                createdAt: now,
                beforeSHA256: Self.sha256(sourceData),
                afterSHA256: Self.sha256(packaged),
                bundleIdentifier: info.bundleID,
                version: info.version,
                replacedPaths: replaced,
                removedSignatureFiles: removedSignature,
                entryCount: entries.count,
                warnings: [
                    "输出为未签名 IPA，必须用爱思重新签名后才能安装。",
                    "只替换了图片文件；Assets.car、Info.plist 与二进制未修改，桌面图标可能不会变化。"
                ],
                outputURL: outputURL
            )
        }.value
    }

    /// Replaces every loose AppIcon*.png entry with one image. Each entry is
    /// resized to its own original pixel dimensions. This is meaningful only
    /// when the app does not render its icon from Assets.car.
    func replaceLooseAppIcons(sourceURL: URL, imageData: Data) async throws -> IPAProcessResult {
        let entries = try await inventory(sourceURL: sourceURL)
            .filter { $0.fileName.hasPrefix("AppIcon") }
        guard !entries.isEmpty else { throw IPAProcessError.noMutations }
        let mutations = entries.map { IPAMutation(path: $0.path, data: imageData) }
        return try await process(sourceURL: sourceURL, mutations: mutations)
    }

    // MARK: - Validation

    static func isWhitelistedImagePath(_ path: String) -> Bool {
        guard path.hasPrefix("Payload/"), path.contains(".app/") else { return false }
        guard !path.contains("_CodeSignature"), !path.contains("../") else { return false }
        let ext = (path as NSString).pathExtension.lowercased()
        return ["png", "jpg", "jpeg"].contains(ext)
    }

    private static func isSignaturePath(_ path: String) -> Bool {
        path.contains("/_CodeSignature/")
            || path.hasSuffix("embedded.mobileprovision")
            || path.hasSuffix("/CodeResources")
    }

    private static func readInfo(from entries: [ZipWriter.Entry]) throws -> (bundleID: String?, version: String?) {
        guard let infoEntry = entries.first(where: {
            $0.path.hasPrefix("Payload/") && $0.path.hasSuffix(".app/Info.plist")
        }) else {
            throw IPAProcessError.invalidInfoPlist
        }
        guard let plist = try? PropertyListSerialization.propertyList(from: infoEntry.data, options: [], format: nil) as? [String: Any] else {
            throw IPAProcessError.invalidInfoPlist
        }
        return (plist["CFBundleIdentifier"] as? String, plist["CFBundleShortVersionString"] as? String)
    }

    // MARK: - Image resizing

    private static func resizeToMatch(replacement: Data, original: Data) -> Data? {
        guard let source = CGImageSourceCreateWithData(original as CFData, nil),
              let originalImage = CGImageSourceCreateImageAtIndex(source, 0, nil),
              let replacementSource = CGImageSourceCreateWithData(replacement as CFData, nil),
              let replacementImage = CGImageSourceCreateImageAtIndex(replacementSource, 0, nil) else {
            return nil
        }

        let width = originalImage.width
        let height = originalImage.height
        guard width > 0, height > 0, width <= 4096, height <= 4096 else { return nil }

        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }

        context.interpolationQuality = .high
        context.draw(replacementImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        guard let outputImage = context.makeImage() else { return nil }

        let type = CGImageSourceGetType(source) ?? (UTType.png.identifier as CFString)
        let output = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(output, type, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, outputImage, nil)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return output as Data
    }

    private static func sha256(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
