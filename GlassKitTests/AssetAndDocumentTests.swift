import XCTest
@testable import GlassKit

@MainActor
final class AssetLibraryTests: XCTestCase {
    private func makeDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("GlassKitAssets-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        addTeardownBlock {
            try? FileManager.default.removeItem(at: url)
        }
        return url
    }

    /// 1x1 transparent PNG.
    private var pngData: Data {
        Data(base64Encoded: "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==")!
    }

    func testImportWritesFileAndIndex() throws {
        let dataStore = InMemoryDataStore()
        let library = AssetLibrary(store: dataStore, directory: try makeDirectory())

        let asset = try library.importImage(data: pngData, kind: .wallpaper, originalName: "wall")
        let wallpapers = library.assets(for: .wallpaper).count
        let loadedImage = library.image(for: asset)
        let fileExists = FileManager.default.fileExists(atPath: library.imageURL(for: asset).path)

        XCTAssertEqual(wallpapers, 1)
        XCTAssertEqual(asset.pixelWidth, 1)
        XCTAssertEqual(asset.pixelHeight, 1)
        XCTAssertTrue(fileExists)
        XCTAssertNotNil(loadedImage)
    }

    func testImportPersistsAcrossInstances() throws {
        let dataStore = InMemoryDataStore()
        let directory = try makeDirectory()
        let first = AssetLibrary(store: dataStore, directory: directory)
        _ = try first.importImage(data: pngData, kind: .icon, originalName: "icon")

        let second = AssetLibrary(store: dataStore, directory: directory)
        let icons = second.assets(for: .icon).count
        let wallpapers = second.assets(for: .wallpaper).count

        XCTAssertEqual(icons, 1)
        XCTAssertEqual(wallpapers, 0)
    }

    func testDeleteRemovesFileAndRecord() throws {
        let library = AssetLibrary(store: InMemoryDataStore(), directory: try makeDirectory())
        let asset = try library.importImage(data: pngData, kind: .wallpaper, originalName: "wall")
        let url = library.imageURL(for: asset)

        try library.delete(asset)

        let remaining = library.assets.count
        let fileExists = FileManager.default.fileExists(atPath: url.path)
        XCTAssertEqual(remaining, 0)
        XCTAssertFalse(fileExists)
    }

    func testInvalidImageIsRejected() throws {
        let library = AssetLibrary(store: InMemoryDataStore(), directory: try makeDirectory())

        var rejected = false
        do {
            _ = try library.importImage(data: Data("not an image".utf8), kind: .icon, originalName: "bad")
        } catch {
            rejected = true
        }

        let remaining = library.assets.count
        XCTAssertTrue(rejected)
        XCTAssertEqual(remaining, 0)
    }
}

@MainActor
final class BeautySchemeDocumentTests: XCTestCase {
    private let service = BeautySchemeDocumentService()

    private func encodePayload(_ payload: SchemeExportPayload) throws -> Data {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(payload)
    }

    func testRoundTripRemapsIdentifiersAndClearsAssets() throws {
        let original = BeautyScheme(
            name: "  蓝  ",
            channel: .wechat,
            cornerRadius: 99,
            backgroundAssetID: UUID(),
            iconAssetID: UUID(),
            fontScale: 3.0
        )

        let data = try service.encode(schemes: [original])
        let decoded = try service.decode(data)
        let scheme = try XCTUnwrap(decoded.first)

        XCTAssertEqual(decoded.count, 1)
        XCTAssertNotEqual(scheme.id, original.id)
        XCTAssertEqual(scheme.name, "蓝")
        XCTAssertNil(scheme.backgroundAssetID)
        XCTAssertNil(scheme.iconAssetID)
        XCTAssertEqual(scheme.cornerRadius, BeautyScheme.cornerRadiusRange.upperBound)
        XCTAssertEqual(scheme.fontScale, BeautyScheme.fontScaleRange.upperBound)
    }

    func testRejectsNewerFormatVersion() throws {
        let payload = SchemeExportPayload(
            formatVersion: SchemeExportPayload.currentFormatVersion + 1,
            exportedAt: Date(),
            schemes: [BeautyScheme(name: "Future", channel: .qq)]
        )

        let data = try encodePayload(payload)
        let localService = service

        var rejected = false
        do {
            _ = try localService.decode(data)
        } catch {
            rejected = true
        }
        XCTAssertTrue(rejected)
    }

    func testRejectsNamelessPreset() throws {
        let data = try service.encode(schemes: [BeautyScheme(name: "   ", channel: .wechat)])
        let localService = service

        var rejected = false
        do {
            _ = try localService.decode(data)
        } catch {
            rejected = true
        }
        XCTAssertTrue(rejected)
    }

    func testDecodesLegacyPresetWithoutNewFields() throws {
        let json = """
        {
          "id": "11111111-1111-1111-1111-111111111111",
          "name": "Legacy",
          "channel": "wechat",
          "font": "rounded",
          "accent": "mint",
          "background": "mist",
          "cornerRadius": 18,
          "createdAt": "2026-01-01T00:00:00Z",
          "updatedAt": "2026-01-01T00:00:00Z"
        }
        """

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let scheme = try decoder.decode(BeautyScheme.self, from: Data(json.utf8))

        XCTAssertEqual(scheme.font, .rounded)
        XCTAssertEqual(scheme.accent, .mint)
        XCTAssertEqual(scheme.fontScale, BeautyScheme.defaultFontScale)
        XCTAssertNil(scheme.backgroundAssetID)
        XCTAssertNil(scheme.iconAssetID)
    }

    func testImportAddsPresetsThroughViewModel() throws {
        let dataStore = InMemoryDataStore()
        let store = BeautySchemeStore(store: dataStore)
        let audit = AuditLogStore(store: dataStore)
        let model = BeautyViewModel(store: store, auditLog: audit)

        let data = try service.encode(schemes: [
            BeautyScheme(name: "One", channel: .wechat),
            BeautyScheme(name: "Two", channel: .qq)
        ])
        let imported = try service.decode(data)
        let count = model.importSchemes(imported)

        let schemeCount = store.schemes.count
        let importEvents = audit.events.filter { $0.kind == .schemeImported }.count

        XCTAssertEqual(count, 2)
        XCTAssertEqual(schemeCount, 2)
        XCTAssertEqual(importEvents, 2)
    }
}
