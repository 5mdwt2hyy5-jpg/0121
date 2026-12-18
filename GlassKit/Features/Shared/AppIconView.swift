import SwiftUI

/// QQ and WeChat icons downloaded from their public App Store listings.
/// The image is displayed as a native squircle; no self-drawn icon is used.
struct AppIconView: View {
    let channel: SocialChannel
    var size: CGFloat = 64

    var body: some View {
        Group {
            if channel == .qq {
                Image("QQAppIcon")
                    .resizable()
                    .scaledToFill()
            } else if channel == .wechat {
                Image("WeChatAppIcon")
                    .resizable()
                    .scaledToFill()
            } else if channel == .douyin {
                Image("DouyinAppIcon")
                    .resizable()
                    .scaledToFill()
            } else {
                RoundedRectangle(cornerRadius: size * 0.23, style: .continuous)
                    .fill(Color(.secondarySystemFill))
                    .overlay {
                        Image(systemName: "app")
                            .font(.system(size: size * 0.3))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.23, style: .continuous))
        .accessibilityLabel(channel == .qq ? "QQ" : (channel == .wechat ? "微信" : (channel == .douyin ? "抖音" : "App")))
    }
}
