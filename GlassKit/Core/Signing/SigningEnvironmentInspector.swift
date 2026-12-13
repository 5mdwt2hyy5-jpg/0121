import Foundation

/// How this very build was signed, as far as an on-device app can tell.
/// The data comes from the embedded provisioning profile, when one exists.
enum SigningProfileKind: String, Codable, CaseIterable, Hashable {
    case unsigned
    case development
    case adHoc
    case appStore
    case enterprise
    case unreadable

    var title: LocalizedText {
        switch self {
        case .unsigned:
            LocalizedText(zhHans: "未签名构建", en: "Unsigned build")
        case .development:
            LocalizedText(zhHans: "开发签名（免费或付费）", en: "Development (free or paid)")
        case .adHoc:
            LocalizedText(zhHans: "Ad Hoc 分发", en: "Ad Hoc")
        case .appStore:
            LocalizedText(zhHans: "App Store 分发", en: "App Store")
        case .enterprise:
            LocalizedText(zhHans: "企业分发", en: "Enterprise")
        case .unreadable:
            LocalizedText(zhHans: "描述文件无法解析", en: "Unreadable profile")
        }
    }

    var explanation: LocalizedText {
        switch self {
        case .unsigned:
            LocalizedText(
                zhHans: "应用内没有描述文件，通常是未签名构建或经第三方重签。无法安装到真机，只能用于检查编译结果。",
                en: "No provisioning profile is embedded. This is usually an unsigned build or a third-party re-sign; it cannot be installed on a device and only verifies that the code compiles."
            )
        case .development:
            LocalizedText(
                zhHans: "描述文件允许调试（get-task-allow）。免费 Apple ID 与付费账号的开发签名在这一层无法区分，有效期通常为 7 天或 1 年。",
                en: "The profile allows debugging (get-task-allow). Free Apple IDs and paid accounts are indistinguishable at this layer; validity is typically 7 days or 1 year."
            )
        case .adHoc:
            LocalizedText(
                zhHans: "描述文件登记了指定设备，只能安装到这些设备上，需要付费开发者账号。",
                en: "The profile lists specific devices. It installs only on those devices and requires a paid developer account."
            )
        case .appStore:
            LocalizedText(
                zhHans: "App Store 分发描述文件，没有登记设备，也不能调试，只能通过 TestFlight 或商店安装。",
                en: "An App Store distribution profile. It lists no devices, cannot be debugged and installs only through TestFlight or the store."
            )
        case .enterprise:
            LocalizedText(
                zhHans: "企业分发描述文件（ProvisionsAllDevices），仅限拥有企业账号的组织内部使用。",
                en: "An enterprise profile (ProvisionsAllDevices), restricted to organisations with an enterprise account."
            )
        case .unreadable:
            LocalizedText(
                zhHans: "检测到描述文件，但无法解析其中的字段，因此不做任何签名方式判断。",
                en: "A profile exists but its fields could not be parsed, so no signing mode is claimed."
            )
        }
    }
}

struct SigningEnvironmentSummary: Hashable {
    let kind: SigningProfileKind
    let profileName: String?
    let teamIdentifier: String?
    let expirationDate: Date?
    let provisionedDeviceCount: Int?
    let allowsDebugging: Bool

    static let unsigned = SigningEnvironmentSummary(
        kind: .unsigned,
        profileName: nil,
        teamIdentifier: nil,
        expirationDate: nil,
        provisionedDeviceCount: nil,
        allowsDebugging: false
    )
}

/// Reads `embedded.mobileprovision` from the bundle. The payload is a CMS
/// envelope around an XML plist; only the plist is parsed and no signature is
/// forged or bypassed.
struct SigningEnvironmentInspector {
    let profileURL: URL?

    init(bundle: Bundle = .main) {
        self.profileURL = bundle.url(forResource: "embedded", withExtension: "mobileprovision")
    }

    init(profileURL: URL?) {
        self.profileURL = profileURL
    }

    func inspect() -> SigningEnvironmentSummary {
        guard let profileURL else { return .unsigned }
        guard let data = try? Data(contentsOf: profileURL) else {
            return SigningEnvironmentSummary(kind: .unreadable, profileName: nil, teamIdentifier: nil, expirationDate: nil, provisionedDeviceCount: nil, allowsDebugging: false)
        }
        return Self.inspect(profileData: data)
    }

    static func inspect(profileData: Data) -> SigningEnvironmentSummary {
        guard let plistData = extractPlistData(from: profileData),
              let plist = try? PropertyListSerialization.propertyList(from: plistData, options: [], format: nil) as? [String: Any] else {
            return SigningEnvironmentSummary(kind: .unreadable, profileName: nil, teamIdentifier: nil, expirationDate: nil, provisionedDeviceCount: nil, allowsDebugging: false)
        }

        let entitlements = plist["Entitlements"] as? [String: Any] ?? [:]
        let devices = plist["ProvisionedDevices"] as? [String]
        let provisionsAllDevices = plist["ProvisionsAllDevices"] as? Bool ?? false
        let allowsDebugging = entitlements["get-task-allow"] as? Bool ?? false

        let teamIdentifier = (plist["TeamIdentifier"] as? [String])?.first
        let kind = classify(
            provisionsAllDevices: provisionsAllDevices,
            allowsDebugging: allowsDebugging,
            provisionedDeviceCount: devices?.count
        )

        return SigningEnvironmentSummary(
            kind: kind,
            profileName: plist["Name"] as? String,
            teamIdentifier: teamIdentifier,
            expirationDate: plist["ExpirationDate"] as? Date,
            provisionedDeviceCount: devices?.count,
            allowsDebugging: allowsDebugging
        )
    }

    /// Pure classification so it can be unit tested without a real profile.
    /// Free and paid development profiles carry the same fields, therefore the
    /// result is intentionally `development` for both.
    static func classify(
        provisionsAllDevices: Bool,
        allowsDebugging: Bool,
        provisionedDeviceCount: Int?
    ) -> SigningProfileKind {
        if provisionsAllDevices { return .enterprise }
        if allowsDebugging { return .development }
        if let count = provisionedDeviceCount, count > 0 { return .adHoc }
        return .appStore
    }

    static func extractPlistData(from data: Data) -> Data? {
        guard let start = data.range(of: Data("<?xml".utf8))?.lowerBound,
              let endRange = data.range(of: Data("</plist>".utf8), options: .backwards) else {
            return nil
        }
        let end = endRange.upperBound
        guard start < end else { return nil }
        return data.subdata(in: start..<end)
    }
}
