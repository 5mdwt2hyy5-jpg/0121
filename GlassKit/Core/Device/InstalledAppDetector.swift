import Foundation
import UIKit

/// The clients GlassKit adapts in later phases.
enum SocialChannel: String, Codable, CaseIterable, Identifiable, Hashable {
    case wechat
    case qq
    case douyin
    case custom

    var id: String { rawValue }

    var displayName: LocalizedText {
        switch self {
        case .wechat: LocalizedText(zhHans: "微信", en: "WeChat")
        case .qq: LocalizedText(zhHans: "QQ", en: "QQ")
        case .douyin: LocalizedText(zhHans: "抖音", en: "Douyin")
        case .custom: LocalizedText(zhHans: "自定义 App", en: "Custom app")
        }
    }

    /// Scheme used only to answer "is this app installed?". It cannot reveal
    /// the installed version.
    var detectionURLScheme: String {
        switch self {
        case .wechat: "weixin://"
        case .qq: "mqq://"
        case .douyin: "snssdk1128://"
        case .custom: "glasskit-custom://"
        }
    }

    /// Bundle identifier prefixes used to match an imported IPA to this client.
    /// A prefix match is a hint, not proof: the user still confirms the file.
    var bundlePrefixes: [String] {
        switch self {
        case .wechat: ["com.tencent.xin"]
        case .qq: ["com.tencent.mqq", "com.tencent.qq"]
        case .douyin: ["com.ss.iphone.ugc.Aweme", "com.ss.iphone.ugc.aweme"]
        case .custom: []
        }
    }
}

struct SocialAppPresence: Hashable {
    let channel: SocialChannel
    let isInstalled: Bool
}

/// Installation detection through `canOpenURL`. iOS does not expose another
/// app's version to third parties, so GlassKit reports it as unavailable
/// instead of guessing.
@MainActor
struct InstalledAppDetector {
    func presence(of channel: SocialChannel) -> SocialAppPresence {
        guard let url = URL(string: channel.detectionURLScheme) else {
            return SocialAppPresence(channel: channel, isInstalled: false)
        }
        return SocialAppPresence(channel: channel, isInstalled: UIApplication.shared.canOpenURL(url))
    }
}
