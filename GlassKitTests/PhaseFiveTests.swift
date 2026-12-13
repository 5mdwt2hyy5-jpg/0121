import XCTest
@testable import GlassKit

@MainActor
final class RuntimeEnvironmentProbeTests: XCTestCase {
    private let device = DeviceProfile(
        model: "iPhone",
        machineIdentifier: "iPhone17,1",
        systemName: "iOS",
        systemVersion: "26.1",
        isSimulator: false
    )

    func testCleanDeviceReportsNoInjection() {
        var probe = RuntimeEnvironmentProbe()
        probe.fileExists = { _ in false }
        probe.environment = [:]
        probe.canOpenURL = { _ in false }

        let assessment = probe.assess(signing: .unsigned, device: device)

        let allows = assessment.allowsInjection
        XCTAssertFalse(allows)
        XCTAssertTrue(assessment.jailbreakIndicators.isEmpty)
    }

    func testJailbreakPathIsDetected() {
        var probe = RuntimeEnvironmentProbe()
        probe.fileExists = { $0 == "/var/jb" }
        probe.environment = [:]
        probe.canOpenURL = { _ in false }

        let assessment = probe.assess(signing: .unsigned, device: device)

        let allows = assessment.allowsInjection
        let indicators = assessment.jailbreakIndicators
        XCTAssertTrue(allows)
        XCTAssertEqual(indicators, ["/var/jb"])
    }

    func testInjectedLibraryIsDetected() {
        var probe = RuntimeEnvironmentProbe()
        probe.fileExists = { _ in false }
        probe.environment = ["DYLD_INSERT_LIBRARIES": "/usr/lib/libhook.dylib"]
        probe.canOpenURL = { _ in false }

        let assessment = probe.assess(signing: .unsigned, device: device)

        let allows = assessment.allowsInjection
        let libraries = assessment.injectedLibraries
        XCTAssertTrue(allows)
        XCTAssertEqual(libraries, ["/usr/lib/libhook.dylib"])
    }

    func testInjectionToolSchemeIsDetected() {
        var probe = RuntimeEnvironmentProbe()
        probe.fileExists = { _ in false }
        probe.environment = [:]
        probe.canOpenURL = { $0 == "sileo://" }

        let assessment = probe.assess(signing: .unsigned, device: device)

        let allows = assessment.allowsInjection
        let schemes = assessment.injectionToolSchemes
        XCTAssertTrue(allows)
        XCTAssertEqual(schemes, ["sileo://"])
    }
}

@MainActor
final class AdaptationEngineTests: XCTestCase {
    private let engine = AdaptationEngine()

    private func record(
        id: String,
        version: String = "1.0.0",
        minimumIOS: String = "17.0",
        wechat: [String] = ["8.0"],
        qq: [String] = [],
        capabilities: [String] = []
    ) -> PluginRecord {
        PluginRecord(
            manifest: PluginManifest(
                id: id,
                name: id,
                version: version,
                author: "t",
                source: "local",
                minimumIOSVersion: minimumIOS,
                supportedWeChatVersions: wechat,
                supportedQQVersions: qq,
                capabilities: capabilities
            ),
            sourceFileName: "\(id).json"
        )
    }

    private func environment(allowsInjection: Bool = false) -> RuntimeEnvironmentAssessment {
        RuntimeEnvironmentAssessment(
            isSimulator: false,
            systemVersion: "26.1",
            deviceModel: "iPhone",
            injectedLibraries: [],
            jailbreakIndicators: [],
            injectionToolSchemes: [],
            signingKind: "unsigned",
            allowsInjection: allowsInjection,
            note: .zh("test")
        )
    }

    private let scheme = BeautyScheme(name: "Test", channel: .wechat)

    func testMissingCapabilityIsReportedAsMissing() {
        let report = engine.build(
            scheme: scheme,
            plugins: [],
            environment: environment(),
            systemVersion: "26.1"
        )

        let chat = report.areas.first { $0.areaID == "chat" }
        XCTAssertEqual(chat?.status, .missing)
        XCTAssertEqual(chat?.requiredCapability, "wechat.chat")
        XCTAssertEqual(report.riskIDs, ["client-binary", "unknown-dylib"])
        XCTAssertEqual(report.formatVersion, AdaptationReport.currentFormatVersion)
    }

    func testDeclaredCapabilityIsCovered() {
        let plugin = record(id: "com.example.chat", capabilities: ["wechat.chat"])
        let report = engine.build(
            scheme: scheme,
            plugins: [plugin],
            environment: environment(),
            systemVersion: "26.1"
        )

        let chat = report.areas.first { $0.areaID == "chat" }
        XCTAssertEqual(chat?.status, .covered)
        XCTAssertEqual(chat?.candidates.first?.compatible, true)
    }

    func testTooNewIOSIsIncompatible() {
        let plugin = record(id: "com.example.chat", minimumIOS: "99.0", capabilities: ["wechat.chat"])
        let report = engine.build(
            scheme: scheme,
            plugins: [plugin],
            environment: environment(),
            systemVersion: "26.1"
        )

        let chat = report.areas.first { $0.areaID == "chat" }
        XCTAssertEqual(chat?.status, .incompatible)
        XCTAssertEqual(chat?.candidates.first?.compatible, false)
    }

    func testPluginWithoutChannelVersionsIsIncompatible() {
        let plugin = record(id: "com.example.chat", wechat: [], capabilities: ["wechat.chat"])
        let report = engine.build(
            scheme: scheme,
            plugins: [plugin],
            environment: environment(),
            systemVersion: "26.1"
        )

        let chat = report.areas.first { $0.areaID == "chat" }
        XCTAssertEqual(chat?.status, .incompatible)
    }

    func testQQSchemeUsesQQCapabilities() {
        let qqScheme = BeautyScheme(name: "QQ", channel: .qq)
        let plugin = record(id: "com.example.qq", wechat: [], qq: ["9.0"], capabilities: ["qq.tabBar"])
        let report = engine.build(
            scheme: qqScheme,
            plugins: [plugin],
            environment: environment(),
            systemVersion: "26.1"
        )

        XCTAssertEqual(report.channel, .qq)
        let tabBar = report.areas.first { $0.areaID == "tabBar" }
        XCTAssertEqual(tabBar?.requiredCapability, "qq.tabBar")
        XCTAssertEqual(tabBar?.status, .covered)
    }
}

@MainActor
final class VerificationStoreTests: XCTestCase {
    func testAddAndReload() {
        let dataStore = InMemoryDataStore()
        let store = VerificationStore(store: dataStore)
        let schemeID = UUID()

        store.add(ClientVerification(
            schemeID: schemeID,
            channel: .wechat,
            note: "checked on device",
            outcomes: ["chat": .works, "tabBar": .partial]
        ))

        let reloaded = VerificationStore(store: dataStore)
        XCTAssertEqual(reloaded.verifications.count, 1)
        XCTAssertEqual(reloaded.verifications(for: schemeID).first?.outcomes["chat"], .works)
    }

    func testDeleteRemovesRecord() {
        let store = VerificationStore(store: InMemoryDataStore())
        let verification = ClientVerification(
            schemeID: UUID(),
            channel: .qq,
            note: "",
            outcomes: [:]
        )
        store.add(verification)
        store.delete(id: verification.id)

        let count = store.verifications.count
        XCTAssertEqual(count, 0)
    }
}
