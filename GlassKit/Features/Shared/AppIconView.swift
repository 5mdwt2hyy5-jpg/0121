import SwiftUI
import UIKit

/// Shows a real icon extracted from the user's imported IPA. Without an IPA it
/// shows an honest placeholder; no self-drawn or imitation brand icon is used.
struct AppIconView: View {
    @Environment(AppContainer.self) private var container
    let channel: SocialChannel
    var size: CGFloat = 64

    @State private var image: UIImage?

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                RoundedRectangle(cornerRadius: size * 0.23, style: .continuous)
                    .fill(Color(.secondarySystemFill))
                    .overlay {
                        Text(channel == .qq ? "QQ" : (channel == .wechat ? "微" : "App"))
                            .font(.system(size: size * 0.28, weight: .semibold))
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.23, style: .continuous))
        .task(id: container.analysisStore.analyses.count) {
            image = IPAIconExtractor.icon(for: channel, container: container)
        }
    }
}
