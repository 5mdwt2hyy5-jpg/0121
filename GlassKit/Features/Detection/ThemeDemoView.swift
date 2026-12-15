import SwiftUI

/// Inline channel-specific demo for a theme. WeChat and QQ show a chat mock;
/// Douyin shows its feed layout. All of it is rendered locally from theme data.
struct ThemeDemoView: View {
    @Environment(AppSettings.self) private var settings
    let scheme: BeautyScheme

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            InteractiveAppPreview(
                channel: scheme.channel,
                scheme: scheme,
                scenario: .mixed,
                dark: false,
                animated: scheme.bubbleAnimation == true,
                language: language
            )
            .frame(height: 380)

            NavigationLink {
                BeautyFullPreviewView(scheme: scheme)
            } label: {
                Label(t("打开全屏演示", "Open full demo"), systemImage: "rectangle.expand.vertical")
                    .font(.caption)
            }

            Text(scheme.channel == .douyin
                 ? t("抖音没有聊天界面：演示展示视频页的导航与按钮配色，气泡不适用。",
                     "Douyin has no chat UI: the demo shows feed navigation and button colours; bubbles do not apply.")
                 : t("演示按当前主题数据渲染，只用于预览，不会写入微信或 QQ。",
                     "The demo renders with this theme's data for preview only; it is not written to WeChat or QQ."))
                .font(.caption2)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
        }
    }
}
