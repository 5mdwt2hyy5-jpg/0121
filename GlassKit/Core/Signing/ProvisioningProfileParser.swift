import Foundation

struct ProvisioningProfileSummary: Codable, Hashable, Sendable {
    let name: String?
    let teamIdentifier: String?
    let applicationIdentifier: String?
    let expirationDate: Date?
    let provisionedDeviceCount: Int?
    let provisionsAllDevices: Bool
    let getTaskAllow: Bool
    let appGroups: [String]
    let keychainGroups: [String]
    let certificateCount: Int

    var isExpired: Bool {
        guard let expirationDate else { return false }
        return expirationDate < Date()
    }
}

struct ProvisioningProfileContent {
    let summary: ProvisioningProfileSummary
    let certificateDERs: [Data]
}

/// Parses the XML plist inside an embedded.mobileprovision (CMS) envelope.
/// Only read-only inspection is performed; no signature is verified or forged.
enum ProvisioningProfileParser {
    static func parse(data: Data) -> ProvisioningProfileContent? {
        guard let plistData = SigningEnvironmentInspector.extractPlistData(from: data),
              let plist = try? PropertyListSerialization.propertyList(from: plistData, options: [], format: nil) as? [String: Any] else {
            return nil
        }

        return parse(plist: plist)
    }

    static func parse(plist: [String: Any]) -> ProvisioningProfileContent? {
        let entitlements = plist["Entitlements"] as? [String: Any] ?? [:]
        let certificates = (plist["DeveloperCertificates"] as? [Data]) ?? []

        let summary = ProvisioningProfileSummary(
            name: plist["Name"] as? String,
            teamIdentifier: (plist["TeamIdentifier"] as? [String])?.first,
            applicationIdentifier: entitlements["application-identifier"] as? String,
            expirationDate: plist["ExpirationDate"] as? Date,
            provisionedDeviceCount: (plist["ProvisionedDevices"] as? [String])?.count,
            provisionsAllDevices: plist["ProvisionsAllDevices"] as? Bool ?? false,
            getTaskAllow: entitlements["get-task-allow"] as? Bool ?? false,
            appGroups: entitlements["com.apple.security.application-groups"] as? [String] ?? [],
            keychainGroups: entitlements["keychain-access-groups"] as? [String] ?? [],
            certificateCount: certificates.count
        )

        return ProvisioningProfileContent(summary: summary, certificateDERs: certificates)
    }
}
