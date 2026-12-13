import XCTest
@testable import GlassKit

final class SigningEnvironmentInspectorTests: XCTestCase {
    func testClassifiesEnterpriseProfile() {
        XCTAssertEqual(
            SigningEnvironmentInspector.classify(
                provisionsAllDevices: true,
                allowsDebugging: true,
                provisionedDeviceCount: 4
            ),
            .enterprise
        )
    }

    func testClassifiesDevelopmentProfile() {
        XCTAssertEqual(
            SigningEnvironmentInspector.classify(
                provisionsAllDevices: false,
                allowsDebugging: true,
                provisionedDeviceCount: 2
            ),
            .development
        )
    }

    func testClassifiesAdHocProfile() {
        XCTAssertEqual(
            SigningEnvironmentInspector.classify(
                provisionsAllDevices: false,
                allowsDebugging: false,
                provisionedDeviceCount: 12
            ),
            .adHoc
        )
    }

    func testClassifiesAppStoreProfile() {
        XCTAssertEqual(
            SigningEnvironmentInspector.classify(
                provisionsAllDevices: false,
                allowsDebugging: false,
                provisionedDeviceCount: nil
            ),
            .appStore
        )
    }

    func testParsesEmbeddedProfilePayload() throws {
        let expiration = Date(timeIntervalSince1970: 1_800_000_000)
        let plist: [String: Any] = [
            "Name": "AdHoc Profile",
            "TeamIdentifier": ["TEAM123456"],
            "ExpirationDate": expiration,
            "ProvisionedDevices": ["device-a", "device-b"],
            "Entitlements": ["get-task-allow": false]
        ]

        let xml = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
        var payload = Data("CMS-ENVELOPE".utf8)
        payload.append(xml)
        payload.append(contentsOf: [0, 0, 0])

        let summary = SigningEnvironmentInspector.inspect(profileData: payload)

        XCTAssertEqual(summary.kind, .adHoc)
        XCTAssertEqual(summary.profileName, "AdHoc Profile")
        XCTAssertEqual(summary.teamIdentifier, "TEAM123456")
        XCTAssertEqual(summary.expirationDate, expiration)
        XCTAssertEqual(summary.provisionedDeviceCount, 2)
        XCTAssertFalse(summary.allowsDebugging)
    }

    func testUnparseablePayloadIsReportedAsUnreadable() {
        let summary = SigningEnvironmentInspector.inspect(profileData: Data("not a profile".utf8))
        XCTAssertEqual(summary.kind, .unreadable)
    }

    func testExtractPlistReturnsNilWithoutXML() {
        XCTAssertNil(SigningEnvironmentInspector.extractPlistData(from: Data("garbage".utf8)))
    }
}
