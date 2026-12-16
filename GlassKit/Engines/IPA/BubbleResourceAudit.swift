import Foundation

/// Heuristic candidates for loose chat-bubble images inside an imported IPA.
/// These are candidates only: the target app's real loader and version must be
/// verified before calling a replacement successful.
struct BubbleResourceCandidate: Identifiable, Hashable {
    let path: String
    let side: String
    let confidence: String
    let reason: String
    var id: String { path }
}

struct BubbleResourceAuditResult {
    let candidates: [BubbleResourceCandidate]
    let summary: String
    let blockers: [String]
    let hasCompiledAssets: Bool
}

enum BubbleResourceAudit {
    static func audit(
        channel: SocialChannel,
        bundleID: String?,
        entries: [IPAImageEntry],
        hasAssetsCar: Bool?
    ) -> BubbleResourceAuditResult {
        let compiled = hasAssetsCar == true
        var candidates: [BubbleResourceCandidate] = []
        for entry in entries {
            let name = entry.fileName.lowercased()
            let path = entry.path.lowercased()
            let looksLikeBubble = name.contains("bubble") || (path.contains("chat") && (name.contains("receiver") || name.contains("sender")))
            guard looksLikeBubble else { continue }
            let side: String
            if name.contains("receiver") || name.contains("left") || name.contains("receive") {
                side = "左侧接收"
            } else if name.contains("sender") || name.contains("right") || name.contains("send") {
                side = "右侧发送"
            } else {
                side = "未判定左右"
            }
            candidates.append(BubbleResourceCandidate(
                path: entry.path,
                side: side,
                confidence: "候选（未验证）",
                reason: "文件名包含 bubble/chat 相关片段；未确认是否为目标版本实际加载的聊天气泡。"
            ))
        }

        var blockers: [String] = []
        if compiled {
            blockers.append("IPA 中包含 Assets.car（编译后的资源目录）。聊天气泡很可能由它或客户端代码绘制；本应用不会修改 Assets.car。")
        }
        if candidates.isEmpty {
            blockers.append("没有找到文件名可识别的散装气泡 PNG/JPEG。不能安全地自动替换。")
        }
        if channel == .wechat {
            blockers.append("微信主题/气泡可能由客户端数据目录内的主题包或受支持的插件加载；仅替换 IPA 内散装图片未必是真实加载路径。")
        } else if channel == .qq {
            blockers.append("QQ 的皮肤/主题资源可能位于应用数据目录、缓存主题包或编译资源中；当前没有目标版本的已验证路径清单。")
        } else if channel != .custom {
            blockers.append("该应用没有已验证的聊天气泡资源适配。")
        }

        let summary: String
        if candidates.isEmpty {
            summary = "未发现可确认的散装气泡候选；当前不能执行自动气泡替换。"
        } else {
            summary = "发现 \(candidates.count) 个候选路径；它们是文件名启发式匹配，尚未验证为 QQ/微信实际加载的聊天气泡资源。"
        }
        return BubbleResourceAuditResult(candidates: candidates, summary: summary, blockers: blockers, hasCompiledAssets: compiled)
    }
}
