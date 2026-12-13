import Foundation

enum CompatibilityStatus: String, Codable, CaseIterable, Hashable {
    case notEvaluated
    case compatible
    case warning
    case unsupported

    var rank: Int {
        switch self {
        case .notEvaluated: 0
        case .compatible: 1
        case .warning: 2
        case .unsupported: 3
        }
    }

    var localizedTitle: LocalizedText {
        switch self {
        case .notEvaluated: LocalizedText(zhHans: "未检测", en: "Not checked")
        case .compatible: LocalizedText(zhHans: "兼容", en: "Compatible")
        case .warning: LocalizedText(zhHans: "需注意", en: "Needs attention")
        case .unsupported: LocalizedText(zhHans: "不兼容", en: "Incompatible")
        }
    }
}

struct CompatibilityIssue: Identifiable, Hashable {
    let id: String
    let severity: CompatibilityStatus
    let message: LocalizedText
    let resolution: LocalizedText
}

struct CompatibilityResult: Hashable {
    let status: CompatibilityStatus
    let issues: [CompatibilityIssue]

    init(status: CompatibilityStatus, issues: [CompatibilityIssue] = []) {
        self.status = status
        self.issues = issues
    }

    static let notEvaluated = CompatibilityResult(status: .notEvaluated)
}

/// Rule based compatibility. It only uses data GlassKit can actually read:
/// the device system version, the manifest, the other manifests the user
/// imported, and (when available) a client version. When the client version is
/// unknown the result is a warning, never a fabricated "compatible".
struct CompatibilityEngine {
    func evaluate(
        manifest: PluginManifest,
        systemVersion: SemanticVersion,
        installedPlugins: [PluginManifest],
        channel: SocialChannel,
        clientVersion: SemanticVersion?
    ) -> CompatibilityResult {
        var issues: [CompatibilityIssue] = []

        if let required = SemanticVersion(manifest.minimumIOSVersion) {
            if systemVersion < required {
                issues.append(CompatibilityIssue(
                    id: "ios",
                    severity: .unsupported,
                    message: LocalizedText(
                        zhHans: "需要 iOS \(required) 或更高版本，当前为 \(systemVersion)。",
                        en: "Requires iOS \(required) or later; this device runs \(systemVersion)."
                    ),
                    resolution: LocalizedText(
                        zhHans: "升级系统，或寻找支持当前系统版本的插件版本。",
                        en: "Update iOS, or use a plugin build that supports this system version."
                    )
                ))
            }
        } else {
            issues.append(CompatibilityIssue(
                id: "ios-unreadable",
                severity: .warning,
                message: LocalizedText(
                    zhHans: "清单中的最低系统版本无法解析，无法核对。",
                    en: "The manifest's minimum iOS version cannot be parsed, so it cannot be checked."
                ),
                resolution: LocalizedText(
                    zhHans: "向插件作者确认支持的 iOS 版本。",
                    en: "Ask the plugin author which iOS versions are supported."
                )
            ))
        }

        let declaredVersions = manifest.supportedVersions(for: channel)
        if declaredVersions.isEmpty {
            issues.append(CompatibilityIssue(
                id: "channel-undeclared",
                severity: .warning,
                message: LocalizedText(
                    zhHans: "清单未声明支持的\(channel.displayName.zhHans)版本。",
                    en: "The manifest does not declare supported \(channel.displayName.en) versions."
                ),
                resolution: LocalizedText(
                    zhHans: "在清单中补充支持的客户端版本，或向作者确认。",
                    en: "Add supported client versions to the manifest, or confirm with the author."
                )
            ))
        } else if let clientVersion {
            if !Self.matches(clientVersion: clientVersion, declared: declaredVersions) {
                issues.append(CompatibilityIssue(
                    id: "channel-version",
                    severity: .unsupported,
                    message: LocalizedText(
                        zhHans: "不支持的\(channel.displayName.zhHans)版本：当前 \(clientVersion)，清单声明 \(declaredVersions.joined(separator: "、"))。",
                        en: "Unsupported \(channel.displayName.en) version: installed \(clientVersion), manifest declares \(declaredVersions.joined(separator: ", "))."
                    ),
                    resolution: LocalizedText(
                        zhHans: "升级或降级客户端到声明支持的版本，或等待插件适配。",
                        en: "Move the client to a supported version, or wait for the plugin to be updated."
                    )
                ))
            }
        } else {
            issues.append(CompatibilityIssue(
                id: "client-unknown",
                severity: .warning,
                message: LocalizedText(
                    zhHans: "无法读取已安装的\(channel.displayName.zhHans)版本，客户端版本兼容性无法确认。",
                    en: "The installed \(channel.displayName.en) version cannot be read, so client compatibility is unconfirmed."
                ),
                resolution: LocalizedText(
                    zhHans: "iOS 不允许第三方应用读取其他应用版本；请在插件详情中手动核对。",
                    en: "iOS does not expose another app's version; verify manually in the plugin details."
                )
            ))
        }

        for dependency in manifest.dependencies where dependency.id != manifest.id {
            guard let installed = installedPlugins.first(where: { $0.id == dependency.id }) else {
                issues.append(CompatibilityIssue(
                    id: "dependency-\(dependency.id)",
                    severity: .unsupported,
                    message: LocalizedText(
                        zhHans: "缺少依赖插件 \(dependency.id)（需要 \(dependency.minimumVersion) 或更高版本）。",
                        en: "Missing dependency \(dependency.id) (requires \(dependency.minimumVersion) or later)."
                    ),
                    resolution: LocalizedText(
                        zhHans: "先导入该依赖插件的清单，再重新检查。",
                        en: "Import the dependency's manifest first, then re-check."
                    )
                ))
                continue
            }

            if let required = SemanticVersion(dependency.minimumVersion),
               let current = SemanticVersion(installed.version),
               current < required {
                issues.append(CompatibilityIssue(
                    id: "dependency-version-\(dependency.id)",
                    severity: .unsupported,
                    message: LocalizedText(
                        zhHans: "依赖插件 \(dependency.id) 版本过低：需要 \(required)，当前 \(current)。",
                        en: "Dependency \(dependency.id) is too old: requires \(required), found \(current)."
                    ),
                    resolution: LocalizedText(
                        zhHans: "更新该依赖插件后重新检查。",
                        en: "Update the dependency, then re-check."
                    )
                ))
            }
        }

        if manifest.riskLevel == .high {
            issues.append(CompatibilityIssue(
                id: "risk-high",
                severity: .warning,
                message: LocalizedText(
                    zhHans: "该插件被标记为高风险，可能修改客户端或使用特殊权限。",
                    en: "This plugin is marked high risk; it may modify the client or use special entitlements."
                ),
                resolution: LocalizedText(
                    zhHans: "确认来源可信并先备份数据；高风险操作无法撤销。",
                    en: "Verify the source and back up first; high risk operations cannot be undone."
                )
            ))
        }

        if !manifest.requiredEntitlements.isEmpty || !manifest.requiredAppGroups.isEmpty {
            issues.append(CompatibilityIssue(
                id: "capabilities",
                severity: .warning,
                message: LocalizedText(
                    zhHans: "插件声明了额外权限（Entitlements / App Groups），当前无法在设备上核验。",
                    en: "The plugin declares extra capabilities (entitlements / App Groups) that cannot be verified on device."
                ),
                resolution: LocalizedText(
                    zhHans: "由签名与安装流程确认描述文件是否包含这些权限。",
                    en: "Confirm with the signing and install flow that the profile carries these capabilities."
                )
            ))
        }

        let status = issues.reduce(CompatibilityStatus.compatible) { partial, issue in
            issue.severity.rank > partial.rank ? issue.severity : partial
        }
        return CompatibilityResult(status: status, issues: issues)
    }

    /// Major and minor must match; patch releases are treated as compatible.
    static func matches(clientVersion: SemanticVersion, declared: [String]) -> Bool {
        declared.contains { raw in
            guard let candidate = SemanticVersion(raw) else { return false }
            let length = min(2, min(candidate.components.count, clientVersion.components.count))
            guard length > 0 else { return false }
            return candidate.components.prefix(length).elementsEqual(clientVersion.components.prefix(length))
        }
    }

    /// Worst status across results; an empty list is "not evaluated".
    static func summary(for results: [CompatibilityResult]) -> CompatibilityStatus {
        guard !results.isEmpty else { return .notEvaluated }
        return results.reduce(CompatibilityStatus.notEvaluated) { partial, result in
            result.status.rank > partial.rank ? result.status : partial
        }
    }
}
