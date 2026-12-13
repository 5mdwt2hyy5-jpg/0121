import XCTest
@testable import GlassKit

@MainActor
final class PluginPackageTests: XCTestCase {
    private func makeDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("GlassKitPackageTests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        addTeardownBlock {
            try? FileManager.default.removeItem(at: url)
        }
        return url
    }

    private func write(_ data: Data, name: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString)-\(name)")
        try data.write(to: url)
        addTeardownBlock {
            try? FileManager.default.removeItem(at: url)
        }
        return url
    }

    func testValidPackageVerifiesDigestAndStoresFile() throws {
        let library = PluginLibrary(store: InMemoryDataStore(), packageDirectory: try makeDirectory())
        let url = try write(PluginPackageFixtures.validPackage, name: "demo.glassplugin")

        let record = try library.importPackage(from: url)

        XCTAssertEqual(record.manifest.id, "com.example.pkg")
        XCTAssertEqual(record.integrityVerified, true)
        XCTAssertEqual(record.computedDigest, PluginPackageFixtures.expectedDigest)
        XCTAssertEqual(record.payloadFiles.count, 2)
        XCTAssertTrue(record.payloadFiles.contains("payload/theme.json"))

        let packageURL = try XCTUnwrap(library.packageURL(for: record))
        XCTAssertTrue(FileManager.default.fileExists(atPath: packageURL.path))
        let size = try XCTUnwrap(library.packageSize(for: record))
        XCTAssertGreaterThan(size, 0)
    }

    func testDigestMismatchIsRejected() throws {
        let library = PluginLibrary(store: InMemoryDataStore(), packageDirectory: try makeDirectory())
        let url = try write(PluginPackageFixtures.mismatchPackage, name: "bad.glassplugin")

        var rejected = false
        do {
            _ = try library.importPackage(from: url)
        } catch let error as AppError {
            if case .pluginIntegrityMismatch = error { rejected = true }
        }

        XCTAssertTrue(rejected)
        XCTAssertTrue(library.records.isEmpty)
    }

    func testPackageWithoutManifestIsRejected() throws {
        let library = PluginLibrary(store: InMemoryDataStore(), packageDirectory: try makeDirectory())
        let url = try write(PluginPackageFixtures.noManifestPackage, name: "nomani.glassplugin")

        var rejected = false
        do {
            _ = try library.importPackage(from: url)
        } catch {
            rejected = true
        }

        XCTAssertTrue(rejected)
        XCTAssertTrue(library.records.isEmpty)
    }

    func testRemovePackageKeepsRecord() throws {
        let library = PluginLibrary(store: InMemoryDataStore(), packageDirectory: try makeDirectory())
        let url = try write(PluginPackageFixtures.validPackage, name: "demo.glassplugin")
        let record = try library.importPackage(from: url)
        let packageURL = try XCTUnwrap(library.packageURL(for: record))

        try library.removePackage(id: record.id)

        let reloaded = try XCTUnwrap(library.record(id: record.id))
        XCTAssertNil(reloaded.packageFileName)
        XCTAssertNil(reloaded.integrityVerified)
        XCTAssertTrue(reloaded.payloadFiles.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: packageURL.path))
    }

    func testPayloadDigestIsOrderIndependent() {
        let a = (path: "payload/a.txt", data: Data("a".utf8))
        let b = (path: "payload/b.txt", data: Data("b".utf8))

        XCTAssertEqual(
            PluginLibrary.payloadDigest([a, b]),
            PluginLibrary.payloadDigest([b, a])
        )
    }

    func testLegacyRecordWithoutPackageFieldsDecodes() throws {
        let json = """
        {
          "manifest": {
            "id": "com.example.legacy",
            "name": "Legacy",
            "version": "1.0.0",
            "author": "t",
            "source": "local",
            "minimumIOSVersion": "17.0"
          },
          "importedAt": "2026-01-01T00:00:00Z",
          "sourceFileName": "legacy.json"
        }
        """

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let record = try decoder.decode(PluginRecord.self, from: Data(json.utf8))

        XCTAssertEqual(record.manifest.id, "com.example.legacy")
        XCTAssertNil(record.packageFileName)
        XCTAssertTrue(record.payloadFiles.isEmpty)
    }
}

final class PluginDependencyAnalyzerTests: XCTestCase {
    private func record(
        id: String,
        version: String = "1.0.0",
        dependencies: [PluginDependency] = [],
        conflictsWith: [String] = []
    ) -> PluginRecord {
        PluginRecord(
            manifest: PluginManifest(
                id: id,
                name: id,
                version: version,
                author: "t",
                source: "local",
                minimumIOSVersion: "17.0",
                dependencies: dependencies,
                conflictsWith: conflictsWith
            ),
            sourceFileName: "\(id).json"
        )
    }

    func testMissingDependencyAndDependents() {
        let records = [record(id: "a", dependencies: [PluginDependency(id: "missing", minimumVersion: "1.0.0")])]
        let analysis = PluginDependencyAnalyzer.analyze(records: records)

        XCTAssertTrue(analysis.issues.contains { $0.kind == .missing && $0.relatedID == "missing" })
        XCTAssertEqual(analysis.dependents(of: "missing"), ["a"])
    }

    func testVersionMismatch() {
        let records = [
            record(id: "a", dependencies: [PluginDependency(id: "b", minimumVersion: "2.0.0")]),
            record(id: "b", version: "1.0.0")
        ]

        let analysis = PluginDependencyAnalyzer.analyze(records: records)
        XCTAssertTrue(analysis.issues.contains { $0.kind == .versionMismatch })
    }

    func testCycleIsDetected() {
        let records = [
            record(id: "a", dependencies: [PluginDependency(id: "b", minimumVersion: "1.0.0")]),
            record(id: "b", dependencies: [PluginDependency(id: "a", minimumVersion: "1.0.0")])
        ]

        let analysis = PluginDependencyAnalyzer.analyze(records: records)
        XCTAssertTrue(analysis.issues.contains { $0.kind == .cycle })
    }

    func testConflictIsDetectedOnce() {
        let records = [
            record(id: "a", conflictsWith: ["b"]),
            record(id: "b", conflictsWith: ["a"])
        ]

        let analysis = PluginDependencyAnalyzer.analyze(records: records)
        XCTAssertEqual(analysis.issues.filter { $0.kind == .conflict }.count, 1)
        XCTAssertEqual(Set(analysis.conflicts(for: "a")), ["b"])
    }

    func testNoIssuesForCleanGraph() {
        let records = [
            record(id: "a", dependencies: [PluginDependency(id: "b", minimumVersion: "1.0.0")]),
            record(id: "b")
        ]

        let analysis = PluginDependencyAnalyzer.analyze(records: records)
        XCTAssertTrue(analysis.issues.isEmpty)
        XCTAssertEqual(analysis.dependents(of: "b"), ["a"])
    }
}

@MainActor
final class PluginIndexTests: XCTestCase {
    private func writeIndex() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString)-index.json")
        try PluginPackageFixtures.indexJSON.write(to: url)
        addTeardownBlock {
            try? FileManager.default.removeItem(at: url)
        }
        return url
    }

    private func record(id: String, version: String) -> PluginRecord {
        PluginRecord(
            manifest: PluginManifest(
                id: id,
                name: id,
                version: version,
                author: "t",
                source: "local",
                minimumIOSVersion: "17.0"
            ),
            sourceFileName: "\(id).json"
        )
    }

    func testImportIndexAndEvaluateUpdates() throws {
        let store = PluginIndexStore(store: InMemoryDataStore())
        try store.importIndex(from: try writeIndex())

        let index = try XCTUnwrap(store.index)
        XCTAssertEqual(index.formatVersion, 1)
        let hasIndexFileName = store.stored?.sourceFileName.hasSuffix("index.json") ?? false
        XCTAssertTrue(hasIndexFileName)

        let installed = record(id: "com.example.pkg", version: "1.0.0")
        let status = PluginUpdateEvaluator.status(for: installed, index: index)
        XCTAssertTrue(status.isOutdated)
        XCTAssertEqual(status.latestVersion, "1.2.0")
        XCTAssertFalse(status.isWithdrawn)
    }

    func testWithdrawnPluginIsFlagged() throws {
        let store = PluginIndexStore(store: InMemoryDataStore())
        try store.importIndex(from: try writeIndex())

        let status = PluginUpdateEvaluator.status(
            for: record(id: "com.example.old", version: "2.0.0"),
            index: store.index
        )
        XCTAssertTrue(status.isWithdrawn)
        XCTAssertFalse(status.isOutdated)
    }

    func testUnknownPluginHasNoStatus() throws {
        let store = PluginIndexStore(store: InMemoryDataStore())
        try store.importIndex(from: try writeIndex())

        let status = PluginUpdateEvaluator.status(
            for: record(id: "com.example.unknown", version: "1.0.0"),
            index: store.index
        )
        XCTAssertEqual(status, .unknown)
    }

    func testIndexSurvivesReload() throws {
        let dataStore = InMemoryDataStore()
        let store = PluginIndexStore(store: dataStore)
        try store.importIndex(from: try writeIndex())

        let reloaded = PluginIndexStore(store: dataStore)
        let sourceName = reloaded.index?.sourceName
        XCTAssertEqual(sourceName, "Example Source")
        let entryCount = reloaded.index?.entries.count
        XCTAssertEqual(entryCount, 2)
    }
}
