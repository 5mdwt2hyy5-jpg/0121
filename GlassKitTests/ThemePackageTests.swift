import CryptoKit
import UIKit
import XCTest
@testable import GlassKit

final class ZipWriterTests: XCTestCase {
    func testRoundTripThroughZipArchive() throws {
        let entries = [
            ZipWriter.Entry(path: "manifest.json", data: Data("{\"a\":1}".utf8), modificationDate: Date()),
            ZipWriter.Entry(path: "resources/a.jpg", data: Data(repeating: 7, count: 512), modificationDate: Date())
        ]
        let archive = try ZipArchive(data: ZipWriter.archive(entries: entries))
        XCTAssertEqual(Set(archive.entries.map(\.path)), Set(entries.map(\.path)))
        let manifestEntry = try XCTUnwrap(archive.entry(path: "manifest.json"))
        XCTAssertEqual(try archive.data(for: manifestEntry), entries[0].data)
        let resourceEntry = try XCTUnwrap(archive.entry(path: "resources/a.jpg"))
        XCTAssertEqual(try archive.data(for: resourceEntry), entries[1].data)
    }
}

@MainActor
final class ThemePackageTests: XCTestCase {
    private func makeLibrary() throws -> AssetLibrary {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        return AssetLibrary(store: InMemoryDataStore(), directory: directory)
    }

    private func sampleImageData() -> Data {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 16))
        let image = renderer.image { context in
            UIColor.systemPink.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 16, height: 16))
        }
        return image.jpegData(compressionQuality: 0.9) ?? Data()
    }

    func testExportAndImportPreservesThemeAndAssets() throws {
        let sourceLibrary = try makeLibrary()
        let wallpaper = try sourceLibrary.importImage(data: sampleImageData(), kind: .wallpaper, originalName: "wall.jpg")
        let bubble = try sourceLibrary.importImage(data: sampleImageData(), kind: .bubble, originalName: "bubble.jpg")

        var scheme = BeautyScheme(name: "Package", channel: .wechat)
        scheme.style = .liquidGlass
        scheme.primaryHex = "#336699"
        scheme.leftBubbleHex = "#112233"
        scheme.rightBubbleImageID = bubble.id
        scheme.backgroundAssetID = wallpaper.id
        scheme.bubbleImageInset = 22

        let exported = try ThemePackageService().export(
            scheme: scheme,
            assetLibrary: sourceLibrary,
            appVersion: "1.1.1"
        )
        XCTAssertTrue(exported.fileName.hasSuffix(".glasstheme"))

        let archive = try ZipArchive(data: exported.data)
        XCTAssertNotNil(archive.entry(path: "manifest.json"))
        XCTAssertNotNil(archive.entry(path: "theme.json"))
        XCTAssertTrue(archive.entries.contains { $0.path.hasPrefix("background/") })
        XCTAssertTrue(archive.entries.contains { $0.path.hasPrefix("bubble_sent/") })
        XCTAssertTrue(archive.entries.contains { $0.path.hasPrefix("preview/") })
        XCTAssertTrue(archive.entries.contains { $0.path == "fonts/README.txt" })

        let targetLibrary = try makeLibrary()
        let imported = try ThemePackageService().readPackage(data: exported.data, assetLibrary: targetLibrary)

        XCTAssertEqual(imported.name, "Package")
        XCTAssertEqual(imported.channel, .wechat)
        XCTAssertEqual(imported.style, .liquidGlass)
        XCTAssertEqual(imported.primaryHex, "#336699")
        XCTAssertEqual(imported.leftBubbleHex, "#112233")
        XCTAssertNotNil(imported.backgroundAssetID)
        XCTAssertNotNil(imported.rightBubbleImageID)
        XCTAssertNotEqual(imported.id, scheme.id)
    }

    func testTamperedThemeIsRejected() throws {
        let library = try makeLibrary()
        let exported = try ThemePackageService().export(
            scheme: BeautyScheme(name: "Tamper", channel: .qq),
            assetLibrary: library,
            appVersion: "1.1.1"
        )

        let archive = try ZipArchive(data: exported.data)
        var entries: [ZipWriter.Entry] = []
        for entry in archive.entries {
            var data = try archive.data(for: entry)
            if entry.path == "theme.json" {
                data.append(Data(" ".utf8))
            }
            entries.append(ZipWriter.Entry(path: entry.path, data: data, modificationDate: Date()))
        }
        let tampered = ZipWriter.archive(entries: entries)

        XCTAssertThrowsError(try ThemePackageService().readPackage(data: tampered, assetLibrary: library))
    }

    func testUnsafePathIsRejected() throws {
        let theme = try JSONEncoder().encode(BeautyScheme(name: "Unsafe", channel: .wechat))
        let manifest = ThemePackageManifest(
            format: ThemePackageService.format,
            schemaVersion: 1,
            createdAt: Date(),
            name: "Unsafe",
            target: .wechat,
            style: nil,
            appVersion: "1.1.1",
            themeSHA256: SHA256Hex.hash(theme),
            assets: [ThemePackageAsset(path: "../escape.jpg", roles: [.icon], sha256: "00", byteCount: 1)],
            checksum: "00"
        )
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let manifestData = try encoder.encode(manifest)
        let data = ZipWriter.archive(entries: [
            ZipWriter.Entry(path: "manifest.json", data: manifestData, modificationDate: Date()),
            ZipWriter.Entry(path: "theme.json", data: theme, modificationDate: Date())
        ])

        XCTAssertThrowsError(try ThemePackageService().readPackage(data: data, assetLibrary: try makeLibrary()))
    }
}

private enum SHA256Hex {
    static func hash(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
}
