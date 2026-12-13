import XCTest
@testable import GlassKit

@MainActor
final class BeautySchemeStoreTests: XCTestCase {
    func testCreateTrimsNameAndPersists() throws {
        let dataStore = InMemoryDataStore()
        let store = BeautySchemeStore(store: dataStore)

        let created = try store.create(BeautyScheme(name: "  淡蓝  ", channel: .wechat))

        XCTAssertEqual(created.trimmedName, "淡蓝")
        XCTAssertEqual(store.schemes.count, 1)

        let reloaded = BeautySchemeStore(store: dataStore)
        XCTAssertEqual(reloaded.schemes.map(\.name), ["淡蓝"])
    }

    func testUpdateChangesTimestampAndValue() throws {
        let store = BeautySchemeStore(store: InMemoryDataStore())
        let created = try store.create(BeautyScheme(name: "A", channel: .qq))

        var edited = created
        edited.accent = .mint
        let updated = try store.update(edited)

        XCTAssertEqual(updated.accent, .mint)
        XCTAssertEqual(store.schemes.first?.accent, .mint)
        XCTAssertGreaterThanOrEqual(updated.updatedAt, created.updatedAt)
    }

    func testDeleteRemovesScheme() throws {
        let store = BeautySchemeStore(store: InMemoryDataStore())
        let created = try store.create(BeautyScheme(name: "A", channel: .qq))

        try store.delete(id: created.id)

        XCTAssertTrue(store.schemes.isEmpty)
    }

    func testDuplicateCreatesIndependentIdentifier() throws {
        let store = BeautySchemeStore(store: InMemoryDataStore())
        let created = try store.create(BeautyScheme(name: "A", channel: .wechat))

        let copy = try store.duplicate(id: created.id)

        XCTAssertNotEqual(copy.id, created.id)
        XCTAssertEqual(store.schemes.count, 2)
        XCTAssertTrue(copy.name.hasPrefix("A"))
    }

    func testFilteringByChannel() throws {
        let store = BeautySchemeStore(store: InMemoryDataStore())
        _ = try store.create(BeautyScheme(name: "W", channel: .wechat))
        _ = try store.create(BeautyScheme(name: "Q", channel: .qq))

        XCTAssertEqual(store.schemes(for: .wechat).map(\.name), ["W"])
        XCTAssertEqual(store.schemes(for: .qq).map(\.name), ["Q"])
    }

    func testUpdateMissingSchemeThrows() {
        let store = BeautySchemeStore(store: InMemoryDataStore())
        XCTAssertThrowsError(try store.update(BeautyScheme(name: "missing", channel: .wechat)))
    }
}

@MainActor
final class PluginLibraryTests: XCTestCase {
    private func writeManifest(_ json: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("manifest-\(UUID().uuidString).json")
        try Data(json.utf8).write(to: url)
        addTeardownBlock {
            try? FileManager.default.removeItem(at: url)
        }
        return url
    }

    private var validManifest: String {
        """
        {
          "id": "com.example.plugin",
          "name": "Example",
          "version": "1.0.0",
          "author": "tester",
          "source": "local",
          "minimumIOSVersion": "17.0",
          "supportedWeChatVersions": ["8.0"],
          "riskLevel": "medium"
        }
        """
    }

    func testImportStoresValidatedManifest() throws {
        let library = PluginLibrary(store: InMemoryDataStore())
        let record = try library.importManifest(from: try writeManifest(validManifest))

        XCTAssertEqual(record.manifest.id, "com.example.plugin")
        XCTAssertEqual(library.records.count, 1)
        XCTAssertEqual(library.manifests.first?.name, "Example")
    }

    func testImportRejectsManifestWithoutIdentifier() throws {
        let library = PluginLibrary(store: InMemoryDataStore())
        let url = try writeManifest(
            """
            { "id": "", "name": "Broken", "version": "1.0.0", "minimumIOSVersion": "17.0" }
            """
        )

        XCTAssertThrowsError(try library.importManifest(from: url))
        XCTAssertTrue(library.records.isEmpty)
    }

    func testImportRejectsMalformedJSON() throws {
        let library = PluginLibrary(store: InMemoryDataStore())
        XCTAssertThrowsError(try library.importManifest(from: try writeManifest("{ not json }")))
    }

    func testImportWithSameIdentifierReplacesRecord() throws {
        let library = PluginLibrary(store: InMemoryDataStore())
        _ = try library.importManifest(from: try writeManifest(validManifest))

        let updated = validManifest.replacingOccurrences(of: "\"1.0.0\"", with: "\"1.0.1\"")
        _ = try library.importManifest(from: try writeManifest(updated))

        XCTAssertEqual(library.records.count, 1)
        XCTAssertEqual(library.records.first?.manifest.version, "1.0.1")
    }

    func testRemoveDeletesRecord() throws {
        let library = PluginLibrary(store: InMemoryDataStore())
        let record = try library.importManifest(from: try writeManifest(validManifest))

        try library.remove(id: record.id)

        XCTAssertTrue(library.records.isEmpty)
    }

    func testManifestValidatedNormalisesIdentifier() throws {
        let manifest = PluginManifest(
            id: "  com.example.spaced  ",
            name: "Example",
            version: "1.0.0",
            author: "",
            source: "",
            minimumIOSVersion: "17.0"
        )

        XCTAssertEqual(try manifest.validated().id, "com.example.spaced")
    }

    func testInvalidVersionIsRejected() {
        let manifest = PluginManifest(
            id: "com.example.plugin",
            name: "Example",
            version: "beta",
            author: "",
            source: "",
            minimumIOSVersion: "17.0"
        )

        XCTAssertThrowsError(try manifest.validated())
    }
}
