import Foundation

extension CompatibilityEngine {
    /// Which clients a manifest targets. A manifest without declared versions
    /// is evaluated against WeChat so the user still sees the generic warnings.
    static func channels(for manifest: PluginManifest) -> [SocialChannel] {
        var result: [SocialChannel] = []
        if !manifest.supportedWeChatVersions.isEmpty { result.append(.wechat) }
        if !manifest.supportedQQVersions.isEmpty { result.append(.qq) }
        if !manifest.supportedDouyinVersions.isEmpty { result.append(.douyin) }
        return result.isEmpty ? [.wechat] : result
    }
}

extension CompatibilityEngine {
    /// Evaluates every client the manifest targets and merges the results with
    /// unique issue identifiers so SwiftUI can render them safely.
    func evaluateAll(
        manifest: PluginManifest,
        systemVersion: SemanticVersion,
        installedPlugins: [PluginManifest],
        clientVersion: SemanticVersion?
    ) -> CompatibilityResult {
        let channels = Self.channels(for: manifest)
        let results = channels.map { channel in
            evaluate(
                manifest: manifest,
                systemVersion: systemVersion,
                installedPlugins: installedPlugins,
                channel: channel,
                clientVersion: clientVersion
            )
        }

        guard !results.isEmpty else { return .notEvaluated }

        let status = results.reduce(CompatibilityStatus.compatible) { partial, result in
            result.status.rank > partial.rank ? result.status : partial
        }

        let issues = results.enumerated().flatMap { index, result in
            result.issues.map { issue in
                CompatibilityIssue(
                    id: "\(index)-\(issue.id)",
                    severity: issue.severity,
                    message: issue.message,
                    resolution: issue.resolution
                )
            }
        }

        return CompatibilityResult(status: status, issues: issues)
    }
}
