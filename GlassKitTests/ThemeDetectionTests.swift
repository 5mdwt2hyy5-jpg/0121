import XCTest
@testable import GlassKit

@MainActor
final class ThemeDetectionTests: XCTestCase {
    private func makeAnalysis(bundle: String = "com.tencent.xin") -> IPAAnalysis {
        IPAAnalysis(
            id: UUID(),
            fileName: "wechat.ipa",
            fileSize: 1024,
            sha256: "abc",
            analyzedAt: Date(),
            storedFileName: "stored.ipa",
            bundleIdentifier: bundle,
            version: "8.0.0",
            buildNumber: "1",
            minimumOS: "17.0",
            executableName: "WeChat",
            architectures: ["arm64"],
            isEncrypted: false,
            hasCodeSignature: true,
            dylibs: [],
            frameworks: [],
            profile: ProvisioningProfileSummary(
                name: "Profile",
                teamIdentifier: "TEAM1",
                applicationIdentifier: "TEAM1.com.tencent.xin",
                expirationDate: Date().addingTimeInterval(86400),
                provisionedDeviceCount: 1,
                provisionsAllDevices: false,
                getTaskAllow: true,
                appGroups: [],
                keychainGroups: [],
                certificateCount: 1
            ),
            certificates: [],
            checks: []
        )
    }

    private func makeCertificate(kind: CertificateKind = .certificate) -> CertificateRecord {
        CertificateRecord(
            id: UUID(),
            kind: kind,
            fileName: kind == .certificate ? "cert.cer" : "profile.mobileprovision",
            storedFileName: "stored",
            sha256: "abc",
            importedAt: Date(),
            subject: "Apple Development",
            teamID: "TEAM1",
            notBefore: Date().addingTimeInterval(-3600),
            notAfter: Date().addingTimeInterval(86400),
            deviceCount: 1
        )
    }

    private func makeImageScheme(assetID: UUID = UUID()) -> BeautyScheme {
        var scheme = BeautyScheme(name: "Image", channel: .wechat)
        scheme.iconAssetID = assetID
        return scheme
    }

    func testPassesWithIPAImageCertificateAndProfile() {
        let assetID = UUID()
        let report = ThemeDetectionEngine().detect(
            scheme: makeImageScheme(assetID: assetID),
            analysis: makeAnalysis(),
            certificates: [makeCertificate(), makeCertificate(kind: .profile)],
            plugins: [],
            existingAssetIDs: [assetID],
            currentIOS: "26.1",
            language: .simplifiedChinese
        )

        XCTAssertTrue(report.canProcess)
        XCTAssertFalse(report.canSign)
        XCTAssertEqual(report.ruleID, "image-resource-v1")
        XCTAssertEqual(report.items.first { $0.id == "resign" }?.status, .needsConfig)
    }

    func testMissingIPABlocksProcessing() {
        let assetID = UUID()
        let report = ThemeDetectionEngine().detect(
            scheme: makeImageScheme(assetID: assetID),
            analysis: nil,
            certificates: [makeCertificate(), makeCertificate(kind: .profile)],
            plugins: [],
            existingAssetIDs: [assetID],
            currentIOS: "26.1",
            language: .simplifiedChinese
        )

        XCTAssertFalse(report.canProcess)
        XCTAssertEqual(report.items.first { $0.id == "target-ipa" }?.status, .needsConfig)
    }

    func testMissingThemeImageBlocksProcessing() {
        var scheme = BeautyScheme(name: "No image", channel: .wechat)
        scheme.iconAssetID = nil
        scheme.backgroundAssetID = nil
        let report = ThemeDetectionEngine().detect(
            scheme: scheme,
            analysis: makeAnalysis(),
            certificates: [makeCertificate(), makeCertificate(kind: .profile)],
            plugins: [],
            existingAssetIDs: [],
            currentIOS: "26.1",
            language: .simplifiedChinese
        )

        XCTAssertFalse(report.canProcess)
        XCTAssertEqual(report.operation, .clientUITheme)
        XCTAssertEqual(report.items.first { $0.id == "engine" }?.status, .researching)
    }

    func testBundleMismatchIsUnsatisfied() {
        let assetID = UUID()
        var scheme = BeautyScheme(name: "Image", channel: .qq)
        scheme.iconAssetID = assetID
        let report = ThemeDetectionEngine().detect(
            scheme: scheme,
            analysis: makeAnalysis(bundle: "com.tencent.xin"),
            certificates: [makeCertificate(), makeCertificate(kind: .profile)],
            plugins: [],
            existingAssetIDs: [assetID],
            currentIOS: "26.1",
            language: .simplifiedChinese
        )

        XCTAssertEqual(report.items.first { $0.id == "bundle-id" }?.status, .unsatisfied)
        XCTAssertFalse(report.canProcess)
    }

    func testReportStorePersists() {
        let store = InMemoryDataStore()
        let reportStore = DetectionReportStore(store: store)
        let report = ThemeDetectionEngine().detect(
            scheme: makeImageScheme(assetID: UUID()),
            analysis: nil,
            certificates: [],
            plugins: [],
            existingAssetIDs: [],
            currentIOS: "26.1",
            language: .simplifiedChinese
        )
        reportStore.add(report)

        let reloaded = DetectionReportStore(store: store)
        XCTAssertEqual(reloaded.reports.count, 1)
        XCTAssertEqual(reloaded.reports.first?.themeName, "Image")
    }
}
