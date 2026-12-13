import XCTest
@testable import GlassKit

final class CompatibilityEngineTests: XCTestCase {
    private let engine = CompatibilityEngine()

    private func makeManifest(
        id: String = "com.example.plugin",
        version: String = "1.0.0",
        minimumIOS: String = "17.0",
        wechatVersions: [String] = ["8.0"],
        qqVersions: [String] = [],
        dependencies: [PluginDependency] = [],
        risk: RiskLevel = .medium,
        entitlements: [String] = []
    ) -> PluginManifest {
        PluginManifest(
            id: id,
            name: "Example",
            version: version,
            author: "tester",
            source: "local",
            minimumIOSVersion: minimumIOS,
            supportedWeChatVersions: wechatVersions,
            supportedQQVersions: qqVersions,
            dependencies: dependencies,
            requiredEntitlements: entitlements,
            riskLevel: risk
        )
    }

    func testCompatibleWhenSystemAndClientMatch() {
        let result = engine.evaluate(
            manifest: makeManifest(),
            systemVersion: SemanticVersion("26.1")!,
            installedPlugins: [],
            channel: .wechat,
            clientVersion: SemanticVersion("8.0.50")!
        )

        XCTAssertEqual(result.status, .compatible)
        XCTAssertTrue(result.issues.isEmpty)
    }

    func testUnsupportedWhenSystemIsTooOld() {
        let result = engine.evaluate(
            manifest: makeManifest(minimumIOS: "99.0"),
            systemVersion: SemanticVersion("26.1")!,
            installedPlugins: [],
            channel: .wechat,
            clientVersion: SemanticVersion("8.0.50")!
        )

        XCTAssertEqual(result.status, .unsupported)
        XCTAssertTrue(result.issues.contains { $0.id == "ios" })
    }

    func testMissingDependencyIsUnsupported() {
        let manifest = makeManifest(
            dependencies: [PluginDependency(id: "com.example.core", minimumVersion: "2.0.0")]
        )

        let result = engine.evaluate(
            manifest: manifest,
            systemVersion: SemanticVersion("26.1")!,
            installedPlugins: [],
            channel: .wechat,
            clientVersion: SemanticVersion("8.0.50")!
        )

        XCTAssertEqual(result.status, .unsupported)
        XCTAssertTrue(result.issues.contains { $0.id == "dependency-com.example.core" })
    }

    func testOldDependencyVersionIsUnsupported() {
        let dependency = makeManifest(id: "com.example.core", version: "1.0.0")
        let manifest = makeManifest(
            dependencies: [PluginDependency(id: "com.example.core", minimumVersion: "2.0.0")]
        )

        let result = engine.evaluate(
            manifest: manifest,
            systemVersion: SemanticVersion("26.1")!,
            installedPlugins: [dependency],
            channel: .wechat,
            clientVersion: SemanticVersion("8.0.50")!
        )

        XCTAssertEqual(result.status, .unsupported)
        XCTAssertTrue(result.issues.contains { $0.id == "dependency-version-com.example.core" })
    }

    func testUnknownClientVersionProducesWarning() {
        let result = engine.evaluate(
            manifest: makeManifest(),
            systemVersion: SemanticVersion("26.1")!,
            installedPlugins: [],
            channel: .wechat,
            clientVersion: nil
        )

        XCTAssertEqual(result.status, .warning)
        XCTAssertTrue(result.issues.contains { $0.id == "client-unknown" })
    }

    func testMismatchedClientVersionIsUnsupported() {
        let result = engine.evaluate(
            manifest: makeManifest(wechatVersions: ["8.0"]),
            systemVersion: SemanticVersion("26.1")!,
            installedPlugins: [],
            channel: .wechat,
            clientVersion: SemanticVersion("9.1.0")!
        )

        XCTAssertEqual(result.status, .unsupported)
        XCTAssertTrue(result.issues.contains { $0.id == "channel-version" })
    }

    func testHighRiskManifestWarns() {
        let result = engine.evaluate(
            manifest: makeManifest(risk: .high),
            systemVersion: SemanticVersion("26.1")!,
            installedPlugins: [],
            channel: .wechat,
            clientVersion: SemanticVersion("8.0.50")!
        )

        XCTAssertEqual(result.status, .warning)
        XCTAssertTrue(result.issues.contains { $0.id == "risk-high" })
    }

    func testDeclaredCapabilitiesWarn() {
        let result = engine.evaluate(
            manifest: makeManifest(entitlements: ["com.apple.security.application-groups"]),
            systemVersion: SemanticVersion("26.1")!,
            installedPlugins: [],
            channel: .wechat,
            clientVersion: SemanticVersion("8.0.50")!
        )

        XCTAssertEqual(result.status, .warning)
        XCTAssertTrue(result.issues.contains { $0.id == "capabilities" })
    }

    func testEvaluateAllUsesUniqueIssueIdentifiers() {
        let manifest = makeManifest(wechatVersions: ["8.0"], qqVersions: ["9.0"])

        let result = engine.evaluateAll(
            manifest: manifest,
            systemVersion: SemanticVersion("26.1")!,
            installedPlugins: [],
            clientVersion: nil
        )

        let identifiers = result.issues.map(\.id)
        XCTAssertEqual(Set(identifiers).count, identifiers.count)
        XCTAssertEqual(result.status, .warning)
    }

    func testSummaryOfNoResultsIsNotEvaluated() {
        XCTAssertEqual(CompatibilityEngine.summary(for: []), .notEvaluated)
    }

    func testSummaryPicksWorstStatus() {
        let results = [
            CompatibilityResult(status: .compatible),
            CompatibilityResult(status: .warning),
            CompatibilityResult(status: .unsupported)
        ]
        XCTAssertEqual(CompatibilityEngine.summary(for: results), .unsupported)
    }

    func testChannelsFallBackToWeChatWhenUndeclared() {
        let manifest = makeManifest(wechatVersions: [], qqVersions: [])
        XCTAssertEqual(CompatibilityEngine.channels(for: manifest), [.wechat])
    }
}
