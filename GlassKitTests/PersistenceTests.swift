import XCTest
@testable import GlassKit

@MainActor
final class PersistenceTests: XCTestCase {
    private func makeDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("GlassKitTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        addTeardownBlock {
            try? FileManager.default.removeItem(at: url)
        }
        return url
    }

    func testJSONStoreRoundTrip() throws {
        let directory = try makeDirectory()
        let store = try JSONFileStore(directory: directory)
        let schemes = [
            BeautyScheme(name: "蓝", channel: .wechat),
            BeautyScheme(name: "QQ", channel: .qq, accent: .mint)
        ]

        try store.save(schemes, to: .beautySchemes)
        let loaded = try store.load([BeautyScheme].self, from: .beautySchemes)

        XCTAssertEqual(loaded, schemes)
        XCTAssertEqual(store.fileInfos().count, 1)
        XCTAssertEqual(store.fileInfos().first?.key, .beautySchemes)
        XCTAssertFalse(store.locationDescription.isEmpty)

        try store.delete(.beautySchemes)
        XCTAssertNil(try store.load([BeautyScheme].self, from: .beautySchemes))
        XCTAssertTrue(store.fileInfos().isEmpty)
    }

    func testMissingDocumentLoadsAsNil() throws {
        let directory = try makeDirectory()
        let store = try JSONFileStore(directory: directory)
        XCTAssertNil(try store.load([BeautyScheme].self, from: .plugins))
    }

    func testInMemoryStoreRoundTrip() throws {
        let store = InMemoryDataStore()
        let settings = AppSettings.Snapshot(language: .english, appearance: .dark)

        try store.save(settings, to: .settings)
        XCTAssertEqual(try store.load(AppSettings.Snapshot.self, from: .settings), settings)

        try store.delete(.settings)
        XCTAssertNil(try store.load(AppSettings.Snapshot.self, from: .settings))
    }

    func testInMemoryStoreReportsSizes() throws {
        let store = InMemoryDataStore()
        try store.save([BeautyScheme(name: "x", channel: .wechat)], to: .beautySchemes)

        let info = try XCTUnwrap(store.fileInfos().first)
        XCTAssertEqual(info.key, .beautySchemes)
        XCTAssertGreaterThan(info.size, 0)
    }
}
