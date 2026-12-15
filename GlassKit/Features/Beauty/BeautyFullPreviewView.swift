import SwiftUI

/// Full-screen interactive channel preview. WeChat and QQ render a chat mock
/// with the theme's bubbles; Douyin renders its feed layout. It is still a local
/// simulation, not a modified client.
struct BeautyFullPreviewView: View {
    @Environment(AppSettings.self) private var settings
    let scheme: BeautyScheme

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        VStack(spacing: 0) {
            InteractiveAppPreview(
                channel: scheme.channel,
                scheme: scheme,
                scenario: .mixed,
                dark: false,
                animated: scheme.bubbleAnimation == true,
                fullScreen: true,
                language: language
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Text(t("模拟预览：点击底栏、聊天列表、气泡输入框、抖音点赞按钮可操作；不会修改目标 App。",
                   "Simulation: tap the tab bar, chat list, message field or Douyin like button; the target app is not modified."))
                .font(.caption2)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
        }
        .background(ScreenBackground())
        .navigationTitle(t("全屏预览", "Full preview"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .tabBar)
    }
}
