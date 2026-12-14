import CryptoKit
import Foundation

enum ThemePackageError: LocalizedError, Equatable {
    case invalidFormat
    case unsupportedVersion
    case missingManifest
    case missingTheme
    case missingResource(String)
    case unsafePath(String)
    case checksumMismatch
    case invalidImage

    var errorDescription: String? {
        switch self {
        case .invalidFormat: "不是 GlassKit 主题包"
        case .unsupportedVersion: "主题包版本不受支持"
        case .missingManifest: "主题包缺少 manifest.json"
        case .missingTheme: "主题包缺少 theme.json"
        case .missingResource(let path): "主题包缺少资源：\(path)"
        case .unsafePath(let path): "主题包含有不安全路径：\(path)"
        case .checksumMismatch: "主题包校验失败，文件可能被修改"
        case .invalidImage: "主题包内的图片无法识别"
        }
    }
}

enum ThemePackageRole: String, Codable, CaseIterable, Hashable {
    case wallpaper
    case icon
    case leftBubble
    case rightBubble
}

struct ThemePackageAsset: Codable, Hashable {
    let path: String
    let roles: [ThemePackageRole]
    let sha256: String
    let byteCount: Int
}

struct ThemePackageManifest: Codable, Hashable {
    let format: String
    let schemaVersion: Int
    let createdAt: Date
    let name: String
    let target: SocialChannel
    let style: ThemeStyle?
    let appVersion: String
    let themeSHA256: String
    let assets: [ThemePackageAsset]
    let checksum: String
}

/// Builds and reads `.glasstheme` packages. A package is a stored ZIP with
/// manifest.json, theme.json and only the referenced image assets. Nothing in
/// the package is executable.
@MainActor
struct ThemePackageService {
    static let format = "com.glasskit.theme"
    static let schemaVersion = 1

    struct Exported {
        let data: Data
        let fileName: String
    }

    func export(
        scheme: BeautyScheme,
        assetLibrary: AssetLibrary,
        appVersion: String
    ) throws -> Exported {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.sortedKeys, .prettyPrinted]
        let themeData = try encoder.encode(scheme)

        var rolesByAsset: [UUID: [ThemePackageRole]] = [:]
        if let id = scheme.backgroundAssetID { rolesByAsset[id, default: []].append(.wallpaper) }
        if let id = scheme.iconAssetID { rolesByAsset[id, default: []].append(.icon) }
        if let id = scheme.leftBubbleImageID { rolesByAsset[id, default: []].append(.leftBubble) }
        if let id = scheme.rightBubbleImageID { rolesByAsset[id, default: []].append(.rightBubble) }

        var assets: [ThemePackageAsset] = []
        var entries: [ZipWriter.Entry] = []
        let now = Date()

        for (assetID, roles) in rolesByAsset.sorted(by: { $0.key.uuidString < $1.key.uuidString }) {
            guard let asset = assetLibrary.asset(id: assetID) else {
                throw ThemePackageError.missingResource(assetID.uuidString)
            }
            let url = assetLibrary.imageURL(for: asset)
            guard let data = try? Data(contentsOf: url) else {
                throw ThemePackageError.missingResource(url.lastPathComponent)
            }
            let extensionName = url.pathExtension.isEmpty ? "jpg" : url.pathExtension
            let path = "resources/\(assetID.uuidString).\(extensionName)"
            assets.append(ThemePackageAsset(
                path: path,
                roles: roles,
                sha256: sha256(data),
                byteCount: data.count
            ))
            entries.append(ZipWriter.Entry(path: path, data: data, modificationDate: now))
        }

        let manifest = ThemePackageManifest(
            format: Self.format,
            schemaVersion: Self.schemaVersion,
            createdAt: now,
            name: scheme.name,
            target: scheme.channel,
            style: scheme.style,
            appVersion: appVersion,
            themeSHA256: sha256(themeData),
            assets: assets,
            checksum: checksum(themeSHA: sha256(themeData), assets: assets)
        )
        let manifestData = try encoder.encode(manifest)

        var allEntries = [
            ZipWriter.Entry(path: "manifest.json", data: manifestData, modificationDate: now),
            ZipWriter.Entry(path: "theme.json", data: themeData, modificationDate: now)
        ]
        allEntries.append(contentsOf: entries)

        let fileName = sanitizedName(scheme.trimmedName) + ".glasstheme"
        return Exported(data: ZipWriter.archive(entries: allEntries), fileName: fileName)
    }

    func readPackage(data: Data, assetLibrary: AssetLibrary) throws -> BeautyScheme {
        let archive = try ZipArchive(data: data)

        guard let manifestEntry = archive.entry(path: "manifest.json") else {
            throw ThemePackageError.missingManifest
        }
        guard let themeEntry = archive.entry(path: "theme.json") else {
            throw ThemePackageError.missingTheme
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let manifestData = try archive.data(for: manifestEntry)
        let manifest = try decoder.decode(ThemePackageManifest.self, from: manifestData)

        guard manifest.format == Self.format else { throw ThemePackageError.invalidFormat }
        guard manifest.schemaVersion == Self.schemaVersion else { throw ThemePackageError.unsupportedVersion }

        let themeData = try archive.data(for: themeEntry)
        guard sha256(themeData) == manifest.themeSHA256 else {
            throw ThemePackageError.checksumMismatch
        }
        guard checksum(themeSHA: manifest.themeSHA256, assets: manifest.assets) == manifest.checksum else {
            throw ThemePackageError.checksumMismatch
        }

        var importedIDs: [String: UUID] = [:]
        var rolesByPath: [String: [ThemePackageRole]] = [:]

        for asset in manifest.assets {
            guard !asset.path.contains(".."), asset.path.hasPrefix("resources/") else {
                throw ThemePackageError.unsafePath(asset.path)
            }
            guard let entry = archive.entry(path: asset.path) else {
                throw ThemePackageError.missingResource(asset.path)
            }
            let resourceData = try archive.data(for: entry)
            guard sha256(resourceData) == asset.sha256 else {
                throw ThemePackageError.checksumMismatch
            }

            let kind: BeautyAssetKind
            if asset.roles.contains(.wallpaper) {
                kind = .wallpaper
            } else if asset.roles.contains(.icon) {
                kind = .icon
            } else {
                kind = .bubble
            }

            let assetRecord: BeautyAsset
            do {
                assetRecord = try assetLibrary.importImage(
                    data: resourceData,
                    kind: kind,
                    originalName: (asset.path as NSString).lastPathComponent
                )
            } catch {
                throw ThemePackageError.invalidImage
            }
            importedIDs[asset.path] = assetRecord.id
            rolesByPath[asset.path] = asset.roles
        }

        var scheme = try decoder.decode(BeautyScheme.self, from: themeData)
        scheme.id = UUID()
        scheme.createdAt = Date()
        scheme.updatedAt = Date()
        scheme.backgroundAssetID = nil
        scheme.iconAssetID = nil
        scheme.leftBubbleImageID = nil
        scheme.rightBubbleImageID = nil

        for (path, roles) in rolesByPath {
            guard let id = importedIDs[path] else { continue }
            for role in roles {
                switch role {
                case .wallpaper: scheme.backgroundAssetID = id
                case .icon: scheme.iconAssetID = id
                case .leftBubble: scheme.leftBubbleImageID = id
                case .rightBubble: scheme.rightBubbleImageID = id
                }
            }
        }

        return scheme
    }

    private func checksum(themeSHA: String, assets: [ThemePackageAsset]) -> String {
        var input = "glasskit-theme\n\(Self.schemaVersion)\n\(themeSHA)\n"
        let ordered = assets.sorted { $0.path < $1.path }
        for asset in ordered {
            let roles = asset.roles.map(\.rawValue).sorted().joined(separator: ",")
            input += "\(asset.path)|\(asset.sha256)|\(roles)\n"
        }
        return sha256(Data(input.utf8))
    }

    private func sha256(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    private func sanitizedName(_ name: String) -> String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = CharacterSet(charactersIn: "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-_")
        let filtered = trimmed.unicodeScalars.map { allowed.contains($0) ? String($0) : "_" }.joined()
        return filtered.isEmpty ? "GlassKitTheme" : filtered
    }
}
