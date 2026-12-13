import XCTest
@testable import GlassKit

final class ZipArchiveTests: XCTestCase {
    func testDeflatedTextEntry() throws {
        let archive = try ZipArchive(data: ZipFixtures.deflateText)
        let entry = try XCTUnwrap(archive.entry(path: "hello.txt"))

        XCTAssertEqual(entry.method, 8)
        XCTAssertEqual(try archive.data(for: entry), ZipFixtures.deflateTextExpected["hello.txt"])
    }

    func testDeflatedBinaryEntry() throws {
        let archive = try ZipArchive(data: ZipFixtures.deflateBinary)
        let entry = try XCTUnwrap(archive.entry(path: "binary.bin"))

        XCTAssertEqual(try archive.data(for: entry), ZipFixtures.deflateBinaryExpected["binary.bin"])
    }

    func testStoredEntry() throws {
        let archive = try ZipArchive(data: ZipFixtures.stored)
        let entry = try XCTUnwrap(archive.entry(path: "stored.txt"))

        XCTAssertEqual(entry.method, 0)
        XCTAssertEqual(try archive.data(for: entry), ZipFixtures.storedExpected["stored.txt"])
    }

    func testEmptyEntry() throws {
        let archive = try ZipArchive(data: ZipFixtures.emptyEntry)
        let entry = try XCTUnwrap(archive.entry(path: "empty.txt"))

        XCTAssertEqual(try archive.data(for: entry), Data())
    }

    func testMultipleEntries() throws {
        let archive = try ZipArchive(data: ZipFixtures.multiEntry)
        XCTAssertEqual(archive.entries.count, 3)

        for (path, expected) in ZipFixtures.multiEntryExpected {
            let entry = try XCTUnwrap(archive.entry(path: path))
            XCTAssertEqual(try archive.data(for: entry), expected, "content mismatch for \(path)")
        }
    }

    func testPartialExtractionStopsAtLimit() throws {
        let archive = try ZipArchive(data: ZipFixtures.deflateBinary)
        let entry = try XCTUnwrap(archive.entry(path: "binary.bin"))

        let prefix = try archive.data(for: entry, limit: 64)
        XCTAssertEqual(prefix.count, 64)
        XCTAssertEqual(prefix, ZipFixtures.deflateBinaryExpected["binary.bin"]?.prefix(64))
    }

    func testRejectsNonZipData() {
        XCTAssertThrowsError(try ZipArchive(data: Data("definitely not a zip".utf8)))
    }
}

final class MachOInspectorTests: XCTestCase {
    private func executableData() throws -> Data {
        let archive = try ZipArchive(data: IPAFixtures.demoIPA)
        let entry = try XCTUnwrap(archive.entry(path: "Payload/Demo.app/Demo"))
        return try archive.data(for: entry)
    }

    func testReadsLoadCommands() throws {
        let info = try MachOInspector.inspect(data: try executableData())

        XCTAssertEqual(info.architectures, ["arm64"])
        XCTAssertTrue(info.hasCodeSignature)
        XCTAssertFalse(info.isEncrypted)
        XCTAssertTrue(info.dylibs.contains("@rpath/Foo.framework/Foo"))
        XCTAssertTrue(info.dylibs.contains("/usr/lib/libSystem.B.dylib"))
        XCTAssertEqual(info.rpaths, ["@executable_path/Frameworks"])
    }

    func testRejectsGarbage() {
        XCTAssertThrowsError(try MachOInspector.inspect(data: Data([0x00, 0x01, 0x02, 0x03])))
    }
}

final class CertificateParserTests: XCTestCase {
    func testParsesValidityDates() throws {
        let summary = try XCTUnwrap(CertificateParser.summary(der: IPAFixtures.certificateDER, index: 0))

        XCTAssertFalse(summary.subject.isEmpty)
        let notBefore = try XCTUnwrap(summary.notBefore)
        let notAfter = try XCTUnwrap(summary.notAfter)
        XCTAssertLessThan(notBefore, notAfter)
    }
}

final class IPAInspectorTests: XCTestCase {
    private let inspector = IPAInspector()

    func testAnalyzesSyntheticIPA() throws {
        let report = try inspector.analyze(
            data: IPAFixtures.demoIPA,
            fileName: "Demo.ipa",
            storedFileName: nil,
            systemVersion: "26.1"
        )

        XCTAssertEqual(report.bundleIdentifier, IPAFixtures.bundleIdentifier)
        XCTAssertEqual(report.version, IPAFixtures.version)
        XCTAssertEqual(report.buildNumber, IPAFixtures.buildNumber)
        XCTAssertEqual(report.executableName, IPAFixtures.executableName)
        XCTAssertEqual(report.profile?.teamIdentifier, IPAFixtures.teamIdentifier)
        XCTAssertEqual(report.profile?.applicationIdentifier, IPAFixtures.applicationIdentifier)
        XCTAssertEqual(report.certificates.count, 1)
        XCTAssertTrue(report.hasCodeSignature)
        XCTAssertFalse(report.isEncrypted)
        XCTAssertEqual(report.dylibs.count, 2)
        XCTAssertEqual(report.frameworks, ["Foo.framework"])
        XCTAssertEqual(report.status, .passed)

        let checkIDs = Set(report.checks.map(\.id))
        XCTAssertTrue(checkIDs.contains("container"))
        XCTAssertTrue(checkIDs.contains("bundle-match"))
        XCTAssertTrue(checkIDs.contains("certificates"))
        XCTAssertEqual(report.checks.first(where: { $0.id == "bundle-match" })?.status, .passed)
        XCTAssertEqual(report.checks.first(where: { $0.id == "profile-expiry" })?.status, .passed)
    }

    func testExpiredProfileFails() throws {
        let future = Date(timeIntervalSinceNow: 60 * 60 * 24 * 365)
        let report = try inspector.analyze(
            data: IPAFixtures.demoIPA,
            fileName: "Demo.ipa",
            storedFileName: nil,
            systemVersion: "26.1",
            now: future
        )

        XCTAssertEqual(report.checks.first(where: { $0.id == "profile-expiry" })?.status, .failed)
        XCTAssertEqual(report.status, .failed)
    }

    func testRejectsNonArchive() {
        XCTAssertThrowsError(try inspector.analyze(
            data: Data("not an ipa".utf8),
            fileName: "bad.ipa",
            storedFileName: nil
        ))
    }
}
