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

        XCTAssertEqual(library.assets(for: .wallpaper).count, 1)
        XCTAssertEqual(asset.pixelWidth, 1)
        XCTAssertEqual(asset.pixelHeight, 1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: library.imageURL(for: asset).path))
        XCTAssertNotNil(library.image(for: asset))
    }

    func testImportPersistsAcrossInstances() throws {
        let dataStore = InMemoryDataStore()
        let directory = try makeDirectory()
        let first = AssetLibrary(store: dataStore, directory: directory)
        _ = try first.importImage(data: pngData, kind: .icon, originalName: "icon")

        let second = AssetLibrary(store: dataStore, directory: directory)

        XCTAssertEqual(second.assets(for: .icon).count, 1)
        XCTAssertEqual(second.assets(for: .wallpaper).count, 0)
    }

    func testDeleteRemovesFileAndRecord() throws {
        let library = AssetLibrary(store: InMemoryDataStore(), directory: try makeDirectory())
        let asset = try library.importImage(data: pngData, kind: .wallpaper, originalName: "wall")
        let url = library.imageURL(for: asset)

        try library.delete(asset)

        XCTAssertTrue(library.assets.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }

    func testInvalidImageIsRejected() throws {
        let library = AssetLibrary(store: InMemoryDataStore(), directory: try makeDirectory())

        XCTAssertThrowsError(try library.importImage(data: Data("not an image".utf8), kind: .icon, originalName: "bad"))
        XCTAssertTrue(library.assets.isEmpty)
    }
}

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
        XCTAssertThrowsError(try service.decode(data))
    }

    func testRejectsNamelessPreset() throws {
        let data = try service.encode(schemes: [BeautyScheme(name: "   ", channel: .wechat)])
        XCTAssertThrowsError(try service.decode(data))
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

        XCTAssertEqual(count, 2)
        XCTAssertEqual(store.schemes.count, 2)
        XCTAssertEqual(audit.events.filter { $0.kind == .schemeImported }.count, 2)
    }
}
