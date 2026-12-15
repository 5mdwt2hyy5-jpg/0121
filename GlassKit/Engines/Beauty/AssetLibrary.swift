import Foundation
import ImageIO
import Observation
import UIKit

/// Local image library for wallpapers and icons. Imported images are decoded
/// once, downscaled to a sane pixel size and stored as JPEG; the original file
/// is never uploaded anywhere.
@MainActor
@Observable
final class AssetLibrary {
    private(set) var assets: [BeautyAsset] = []
    private(set) var lastError: AppError?

    private let store: DataStore
    private let directory: URL
    private let fileManager: FileManager
    private let maximumPixelSize: CGFloat = 1600

    init(store: DataStore, directory: URL, fileManager: FileManager = .default) {
        self.store = store
        self.directory = directory
        self.fileManager = fileManager

        do {
            try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        } catch {
            lastError = .storageUnavailable(error.localizedDescription)
        }
        reload()
    }

    static func defaultDirectory(fileManager: FileManager = .default) throws -> URL {
        guard let base = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else {
            throw AppError.storageUnavailable("Application Support directory not found")
        }
        return base
            .appendingPathComponent("GlassKit", isDirectory: true)
            .appendingPathComponent("Assets", isDirectory: true)
    }

    /// Packages live next to assets but in their own folder.
    static func defaultPackageDirectory(fileManager: FileManager = .default) -> URL {
        let support = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        let directory = support
            .appendingPathComponent("GlassKit", isDirectory: true)
            .appendingPathComponent("Packages", isDirectory: true)
        try? fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory
    }

    func assets(for kind: BeautyAssetKind) -> [BeautyAsset] {
        assets
            .filter { $0.kind == kind }
            .sorted { $0.importedAt > $1.importedAt }
    }

    func asset(id: UUID) -> BeautyAsset? {
        assets.first { $0.id == id }
    }

    func imageURL(for asset: BeautyAsset) -> URL {
        directory.appendingPathComponent(asset.fileName, isDirectory: false)
    }

    func image(for asset: BeautyAsset) -> UIImage? {
        UIImage(contentsOfFile: imageURL(for: asset).path)
    }

    @discardableResult
    func importImage(data: Data, kind: BeautyAssetKind, originalName: String, preservingAlpha: Bool = false) throws -> BeautyAsset {
        guard let prepared = preservingAlpha
            ? Self.preparePNG(data: data, maximumPixelSize: maximumPixelSize)
            : Self.prepareImage(data: data, maximumPixelSize: maximumPixelSize) else {
            throw AppError.invalidAsset("image could not be decoded")
        }

        let fileName = "\(UUID().uuidString).\(preservingAlpha ? "png" : "jpg")"
        let url = directory.appendingPathComponent(fileName, isDirectory: false)

        do {
            try prepared.data.write(to: url, options: .atomic)
        } catch {
            throw AppError.storageUnavailable(error.localizedDescription)
        }

        let asset = BeautyAsset(
            kind: kind,
            fileName: fileName,
            originalName: originalName.isEmpty ? "image" : originalName,
            pixelWidth: prepared.width,
            pixelHeight: prepared.height
        )

        var copy = assets
        copy.append(asset)
        do {
            try persist(copy)
        } catch {
            try? fileManager.removeItem(at: url)
            throw error
        }
        assets = copy
        return asset
    }

    func delete(_ asset: BeautyAsset) throws {
        let url = imageURL(for: asset)
        if fileManager.fileExists(atPath: url.path) {
            try? fileManager.removeItem(at: url)
        }

        var copy = assets
        copy.removeAll { $0.id == asset.id }
        try persist(copy)
        assets = copy
    }

    /// Used when the user deletes the whole local data set.
    func deleteAllFiles() {
        if let contents = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) {
            for url in contents {
                try? fileManager.removeItem(at: url)
            }
        }
        assets = []
        try? store.delete(.beautyAssets)
    }

    func reload() {
        do {
            assets = try store.load([BeautyAsset].self, from: .beautyAssets) ?? []
            lastError = nil
        } catch let error as AppError {
            lastError = error
            AppLog.error("failed to load assets: \(error.localizedDescription)", category: "assets")
        } catch {
            lastError = .decodingFailed(error.localizedDescription)
        }
    }

    private func persist(_ value: [BeautyAsset]) throws {
        do {
            try store.save(value, to: .beautyAssets)
            lastError = nil
        } catch let error as AppError {
            lastError = error
            throw error
        } catch {
            let wrapped = AppError.encodingFailed(error.localizedDescription)
            lastError = wrapped
            throw wrapped
        }
    }

    struct PreparedImage {
        let data: Data
        let width: Int
        let height: Int
    }

    /// Downscales and re-encodes as PNG, preserving transparency for cutouts.
    static func preparePNG(data: Data, maximumPixelSize: CGFloat) -> PreparedImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maximumPixelSize
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else { return nil }
        guard let png = UIImage(cgImage: cgImage).pngData() else { return nil }
        return PreparedImage(data: png, width: cgImage.width, height: cgImage.height)
    }

    /// Downscales to at most `maximumPixelSize` and re-encodes as JPEG. This
    /// keeps a 12 MP photo from being kept at full size in the library.
    static func prepareImage(data: Data, maximumPixelSize: CGFloat) -> PreparedImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else { return nil }

        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: maximumPixelSize
        ]

        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
            return nil
        }

        let image = UIImage(cgImage: cgImage)
        guard let jpeg = image.jpegData(compressionQuality: 0.85) else { return nil }

        return PreparedImage(data: jpeg, width: cgImage.width, height: cgImage.height)
    }
}
