import Foundation
import UIKit

/// The clients GlassKit adapts in later phases.
enum SocialChannel: String, Codable, CaseIterable, Identifiable, Hashable {
    case wechat
    case qq

    var id: String { rawValue }

    var displayName: LocalizedText {
        switch self {
        case .wechat: LocalizedText(zhHans: "微信", en: "WeChat")
        case .qq: LocalizedText(zhHans: "QQ", en: "QQ")
        }
    }

    /// Scheme used only to answer "is this app installed?". It cannot reveal
    /// the installed version.
    var detectionURLScheme: String {
        switch self {
        case .wechat: "weixin://"
        case .qq: "mqq://"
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
