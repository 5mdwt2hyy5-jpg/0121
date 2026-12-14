import UIKit
import XCTest
@testable import GlassKit

@MainActor
final class IPAProcessingTests: XCTestCase {
    private func imageData(color: UIColor, size: CGFloat = 60) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: size, height: size), format: format)
        let image = renderer.image { context in
            color.setFill()
            context.fill(CGRect(x: 0, y: 0, width: size, height: size))
        }
        return image.pngData() ?? Data()
    }

    private func makeSourceIPA(in directory: URL) throws -> URL {
        let info: [String: Any] = [
            "CFBundleIdentifier": "com.demo.app",
            "CFBundleShortVersionString": "1.0",
            "CFBundleVersion": "1",
            "CFBundleExecutable": "Demo",
            "MinimumOSVersion": "17.0"
        ]
        let infoData = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        let data = ZipWriter.archive(entries: [
            ZipWriter.Entry(path: "Payload/Demo.app/", data: Data(), modificationDate: Date()),
            ZipWriter.Entry(path: "Payload/Demo.app/Info.plist", data: infoData, modificationDate: Date()),
            ZipWriter.Entry(path: "Payload/Demo.app/AppIcon60x60@2x.png", data: imageData(color: .systemBlue), modificationDate: Date()),
            ZipWriter.Entry(path: "Payload/Demo.app/Demo", data: Data(repeating: 1, count: 2048), modificationDate: Date()),
            ZipWriter.Entry(path: "Payload/Demo.app/_CodeSignature/CodeResources", data: Data("sig".utf8), modificationDate: Date())
        ])
        let url = directory.appendingPathComponent("demo.ipa")
        try data.write(to: url)
        return url
    }

    func testInventoryFindsIcon() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let source = try makeSourceIPA(in: directory)
        let service = IPAProcessingService(outputDirectory: directory.appendingPathComponent("out", isDirectory: true))
        let entries = try await service.inventory(sourceURL: source)

        XCTAssertEqual(entries.map(\.fileName), ["AppIcon60x60@2x.png"])
        XCTAssertEqual(entries.first?.pixelWidth, 60)
    }

    func testRepackReplacesImageAndStripsSignature() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let source = try makeSourceIPA(in: directory)
        let service = IPAProcessingService(outputDirectory: directory.appendingPathComponent("out", isDirectory: true))
        let replacement = imageData(color: .systemRed)

        let result = try await service.process(
            sourceURL: source,
            mutations: [IPAMutation(path: "Payload/Demo.app/AppIcon60x60@2x.png", data: replacement)]
        )

        XCTAssertEqual(result.replacedPaths, ["Payload/Demo.app/AppIcon60x60@2x.png"])
        XCTAssertFalse(result.removedSignatureFiles.isEmpty)
        XCTAssertNotEqual(result.beforeSHA256, result.afterSHA256)
        XCTAssertEqual(result.bundleIdentifier, "com.demo.app")

        let output = try ZipArchive(data: Data(contentsOf: result.outputURL))
        XCTAssertNil(output.entry(path: "Payload/Demo.app/_CodeSignature/CodeResources"))
        let iconEntry = try XCTUnwrap(output.entry(path: "Payload/Demo.app/AppIcon60x60@2x.png"))
        let iconData = try output.data(for: iconEntry)
        XCTAssertNotEqual(iconData, imageData(color: .systemBlue))
    }

    func testRejectsNonImagePath() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }

        let source = try makeSourceIPA(in: directory)
        let service = IPAProcessingService(outputDirectory: directory.appendingPathComponent("out", isDirectory: true))

        do {
            _ = try await service.process(
                sourceURL: source,
                mutations: [IPAMutation(path: "Payload/Demo.app/Info.plist", data: Data("x".utf8))]
            )
            XCTFail("应当拒绝修改 Info.plist")
        } catch let error as IPAProcessError {
            XCTAssertEqual(error, .unsupportedPath("Payload/Demo.app/Info.plist"))
        }
    }
}
