import Foundation

/// The six signing situations GlassKit explains. Free, paid development,
/// Ad Hoc, App Store, enterprise and unsigned builds are kept strictly apart.
enum SigningModeCatalog {
    static let modes: [SigningMode] = [
        SigningMode(
            kind: .freePersonal,
            title: LocalizedText(zhHans: "免费 Apple ID（个人团队）", en: "Free Apple ID (personal team)"),
            summary: LocalizedText(
                zhHans: "用普通 Apple ID 在 Xcode 或签名工具中生成的开发签名，不需要付费开发者账号。",
                en: "A development signature created with a normal Apple ID in Xcode or a signing tool; no paid developer account is required."
            ),
            requirements: [
                LocalizedText(zhHans: "一个开启双重认证的 Apple ID", en: "An Apple ID with two-factor authentication"),
                LocalizedText(zhHans: "把设备 UDID 登记到个人团队", en: "Register the device UDID with the personal team"),
                LocalizedText(zhHans: "每 7 天重新签名一次", en: "Re-sign every 7 days")
            ],
            limitations: [
                LocalizedText(zhHans: "描述文件 7 天后过期", en: "The profile expires after 7 days"),
                LocalizedText(zhHans: "同一设备同时最多 3 个自签应用", en: "At most 3 sideloaded apps per device"),
                LocalizedText(zhHans: "不支持推送、CloudKit、App Groups 等能力", en: "No push, CloudKit, App Groups or similar capabilities")
            ],
            canInstallOnDevice: true,
            canDistributeThroughStore: false
        ),
        SigningMode(
            kind: .development,
            title: LocalizedText(zhHans: "付费开发签名（Development）", en: "Paid development signing"),
            summary: LocalizedText(
                zhHans: "Apple Developer Program（每年 99 美元）的开发证书与开发描述文件，可调试已登记设备。",
                en: "A development certificate and profile from the Apple Developer Program (99 USD per year) for debugging registered devices."
            ),
            requirements: [
                LocalizedText(zhHans: "有效的开发者会员资格", en: "An active developer membership"),
                LocalizedText(zhHans: "开发证书与开发描述文件", en: "A development certificate and profile"),
                LocalizedText(zhHans: "登记过的测试设备", en: "Registered test devices")
            ],
            limitations: [
                LocalizedText(zhHans: "描述文件通常一年有效，证书可被吊销", en: "Profiles usually last a year; certificates can be revoked"),
                LocalizedText(zhHans: "只能安装到登记设备", en: "Installs only on registered devices"),
                LocalizedText(zhHans: "不能提交 App Store", en: "Cannot be submitted to the App Store")
            ],
            canInstallOnDevice: true,
            canDistributeThroughStore: false
        ),
        SigningMode(
            kind: .adHoc,
            title: LocalizedText(zhHans: "Ad Hoc 分发", en: "Ad Hoc distribution"),
            summary: LocalizedText(
                zhHans: "用分发证书签名，并只安装到描述文件中登记的设备，适合小范围测试。",
                en: "Signed with a distribution certificate and installable only on devices listed in the profile; intended for small test groups."
            ),
            requirements: [
                LocalizedText(zhHans: "付费开发者账号", en: "A paid developer account"),
                LocalizedText(zhHans: "包含设备 UDID 的 Ad Hoc 描述文件", en: "An Ad Hoc profile containing device UDIDs"),
                LocalizedText(zhHans: "分发证书", en: "A distribution certificate")
            ],
            limitations: [
                LocalizedText(zhHans: "每年最多登记 100 台设备", en: "Up to 100 devices per membership year"),
                LocalizedText(zhHans: "需要先收集设备 UDID", en: "Device UDIDs must be collected first"),
                LocalizedText(zhHans: "描述文件过期后需要重新分发", en: "Must be redistributed when the profile expires")
            ],
            canInstallOnDevice: true,
            canDistributeThroughStore: false
        ),
        SigningMode(
            kind: .appStore,
            title: LocalizedText(zhHans: "App Store 分发", en: "App Store distribution"),
            summary: LocalizedText(
                zhHans: "通过 App Store Connect 上传，由 Apple 重新加密与分发，用户从商店安装。",
                en: "Uploaded through App Store Connect and re-encrypted and distributed by Apple; users install it from the store."
            ),
            requirements: [
                LocalizedText(zhHans: "付费开发者账号", en: "A paid developer account"),
                LocalizedText(zhHans: "App Store 分发证书或 Xcode 自动签名", en: "An App Store distribution certificate or automatic signing"),
                LocalizedText(zhHans: "App Store Connect 应用记录", en: "An app record in App Store Connect")
            ],
            limitations: [
                LocalizedText(zhHans: "需要经过 App Review", en: "Requires App Review"),
                LocalizedText(zhHans: "不能把分发 IPA 直接装到设备", en: "The distribution IPA cannot be installed directly"),
                LocalizedText(zhHans: "不能附加调试器", en: "Cannot be debugged")
            ],
            canInstallOnDevice: false,
            canDistributeThroughStore: true
        ),
        SigningMode(
            kind: .enterprise,
            title: LocalizedText(zhHans: "企业分发（Enterprise）", en: "Enterprise distribution"),
            summary: LocalizedText(
                zhHans: "企业开发者账号（每年 299 美元）签名，仅限组织内部员工安装，不经过 App Store。",
                en: "Signed with an enterprise account (299 USD per year) for internal staff only, outside the App Store."
            ),
            requirements: [
                LocalizedText(zhHans: "企业开发者账号", en: "An enterprise developer account"),
                LocalizedText(zhHans: "In-House 描述文件（ProvisionsAllDevices）", en: "An In-House profile (ProvisionsAllDevices)"),
                LocalizedText(zhHans: "组织内部的安装渠道", en: "An internal distribution channel")
            ],
            limitations: [
                LocalizedText(zhHans: "仅限组织内部员工使用", en: "Restricted to the organisation's staff"),
                LocalizedText(zhHans: "滥用会被 Apple 吊销账号", en: "Misuse gets the account revoked by Apple"),
                LocalizedText(zhHans: "用户需要手动信任企业证书", en: "Users must trust the enterprise certificate manually")
            ],
            canInstallOnDevice: true,
            canDistributeThroughStore: false
        ),
        SigningMode(
            kind: .unsigned,
            title: LocalizedText(zhHans: "未签名构建", en: "Unsigned build"),
            summary: LocalizedText(
                zhHans: "只编译不签名，用于验证代码能否构建，通常由云端 CI 产出。",
                en: "Compiled without signing to verify that the code builds, typically produced by cloud CI."
            ),
            requirements: [
                LocalizedText(zhHans: "macOS 与 Xcode 工具链", en: "macOS with the Xcode toolchain"),
                LocalizedText(zhHans: "关闭代码签名的构建参数", en: "Code signing disabled in the build settings")
            ],
            limitations: [
                LocalizedText(zhHans: "不能直接安装到真机", en: "Cannot be installed on a device directly"),
                LocalizedText(zhHans: "需要本地签名后才能运行", en: "Must be signed locally before it runs")
            ],
            canInstallOnDevice: false,
            canDistributeThroughStore: false
        )
    ]

    static func mode(for kind: SigningMode.Kind) -> SigningMode? {
        modes.first { $0.kind == kind }
    }
}
