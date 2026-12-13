import SwiftUI
import UIKit
import XCTest
@testable import GlassKit

final class TargetAdapterTests: XCTestCase {
    func testWeChatDeclaresAllCapabilities() {
        let adapter = TargetAdapters.adapter(for: .wechat)
        XCTAssertEqual(adapter.supportedCapabilities.count, BeautyCapability.allCases.count)
        XCTAssertTrue(adapter.unsupportedList.isEmpty)
    }

    func testQQDoesNotOfferGlassMaterial() {
        let adapter = TargetAdapters.adapter(for: .qq)
        XCTAssertFalse(adapter.supportedCapabilities.contains(.glassMaterial))
        XCTAssertEqual(adapter.requirement(for: .glassMaterial).level, .unsupported)
    }

    func testDouyinHasNoBubbleControls() {
        let adapter = TargetAdapters.adapter(for: .douyin)
        XCTAssertFalse(adapter.supportedCapabilities.contains(.bubbleColor))
        XCTAssertEqual(adapter.requirement(for: .bubbleColor).level, .unsupported)
        XCTAssertEqual(adapter.requirement(for: .primaryColor).pluginCapability, "douyin.appearance")
    }

    func testIconReplacementRequiresResign() {
        for channel in SocialChannel.allCases {
            let requirement = TargetAdapters.adapter(for: channel).requirement(for: .iconReplacement)
            XCTAssertEqual(requirement.level, .resign)
            XCTAssertNil(requirement.pluginCapability)
        }
    }

    func testSanitisationDropsUnsupportedValues() {
        var scheme = BeautyScheme(name: "Douyin", channel: .douyin)
        scheme.bubbleHex = "#FFFFFF"
        scheme.bubbleStyle = .capsule
        scheme.glassMaterial = true
        scheme.spacing = 12
        scheme.iconAssetID = UUID()
        scheme.opacity = 0.8

        let cleaned = scheme.sanitized(for: TargetAdapters.adapter(for: .douyin))

        XCTAssertNil(cleaned.bubbleHex)
        XCTAssertNil(cleaned.bubbleStyle)
        XCTAssertNil(cleaned.glassMaterial)
        XCTAssertNil(cleaned.spacing)
        XCTAssertNotNil(cleaned.iconAssetID) // Douyin supports icon replacement via re-signing
        XCTAssertEqual(cleaned.opacity, 0.8)
    }

    func testSanitisationKeepsSupportedValues() {
        var scheme = BeautyScheme(name: "WeChat", channel: .wechat)
        scheme.bubbleHex = "#112233"
        scheme.glassMaterial = true

        let cleaned = scheme.sanitized(for: TargetAdapters.adapter(for: .wechat))

        XCTAssertEqual(cleaned.bubbleHex, "#112233")
        XCTAssertEqual(cleaned.glassMaterial, true)
    }
}

final class BeautySchemeMigrationTests: XCTestCase {
    func testLegacySchemeDefaultsNewFields() throws {
        let json = """
        {
          "id": "11111111-1111-1111-1111-111111111111",
          "name": "Legacy",
          "channel": "wechat",
          "font": "system",
          "accent": "sky",
          "background": "pureWhite",
          "cornerRadius": 20,
          "createdAt": "2026-01-01T00:00:00Z",
          "updatedAt": "2026-01-01T00:00:00Z"
        }
        """

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let scheme = try decoder.decode(BeautyScheme.self, from: Data(json.utf8))

        XCTAssertNil(scheme.primaryHex)
        XCTAssertNil(scheme.bubbleStyle)
        XCTAssertNil(scheme.opacity)
        XCTAssertFalse(scheme.isFavorite)
        XCTAssertEqual(scheme.fontScale, BeautyScheme.defaultFontScale)
    }

    func testDouyinChannelDecodesFromJSON() throws {
        let json = """
        {
          "id": "22222222-2222-2222-2222-222222222222",
          "name": "Douyin",
          "channel": "douyin",
          "font": "rounded",
          "accent": "mint",
          "background": "mist",
          "cornerRadius": 18,
          "createdAt": "2026-01-01T00:00:00Z",
          "updatedAt": "2026-01-01T00:00:00Z",
          "primaryHex": "#123456",
          "opacity": 0.9,
          "isFavorite": true
        }
        """

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let scheme = try decoder.decode(BeautyScheme.self, from: Data(json.utf8))

        XCTAssertEqual(scheme.channel, .douyin)
        XCTAssertEqual(scheme.primaryHex, "#123456")
        XCTAssertEqual(scheme.opacity, 0.9)
        XCTAssertTrue(scheme.isFavorite)
    }

    func testManifestSupportsDouyinVersions() {
        let manifest = PluginManifest(
            id: "com.example.douyin",
            name: "Douyin Plugin",
            version: "1.0.0",
            author: "t",
            source: "local",
            minimumIOSVersion: "17.0",
            supportedDouyinVersions: ["30.0"]
        )

        XCTAssertEqual(manifest.supportedVersions(for: .douyin), ["30.0"])
        XCTAssertEqual(CompatibilityEngine.channels(for: manifest), [.douyin])
    }
}

@MainActor
final class ColorUtilityTests: XCTestCase {
    func testHexRoundTrip() throws {
        let color = try XCTUnwrap(Color(hex: "#336699"))
        XCTAssertEqual(color.hexString(), "#336699")
    }

    func testInvalidHexReturnsNil() {
        XCTAssertNil(Color(hex: "#GGGGGG"))
        XCTAssertNil(Color(hex: "12345"))
    }

    func testPaletteFromSolidImage() throws {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4))
        let image = renderer.image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }

        let palette = try XCTUnwrap(ImagePalette.palette(from: image))
        XCTAssertEqual(palette.primary.count, 7)
        XCTAssertEqual(palette.secondary.count, 7)
        XCTAssertTrue(palette.primary.hasPrefix("#FF"))
    }
}
