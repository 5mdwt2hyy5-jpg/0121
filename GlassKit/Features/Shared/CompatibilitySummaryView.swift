import SwiftUI

/// Always-on, low-noise compatibility summary. Technical details stay in the
/// detection page; this only shows whether the current theme is usable locally
/// and what real application still needs.
struct CompatibilitySummaryView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(AppContainer.self) private var container

    let scheme: BeautyScheme

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var rule: AdaptationRule { AdaptationRuleCatalog.rule(for: scheme) }

    private var actualState: (title: String, detail: String, tone: Color) {
        if scheme.channel == .douyin {
            return (
                t("当前版本不支持", "Not supported in this version"),
                t("抖音没有聊天界面，且客户端底栏/图标真实替换尚未验证。", "Douyin has no chat UI, and real tab-bar/icon replacement is not verified."),
                GlassTheme.Palette.warning
            )
        }
        if rule.operation == .imageResourceReplacement {
            return (
                t("需要额外配置", "Needs extra setup"),
                t("需要目标 IPA，输出后由爱思等工具重新签名；默认不需要在应用内导入证书。", "Needs the target IPA and external re-signing in 爱思; certificate import is not required by default."),
                GlassTheme.Palette.warning
            )
        }
        return (
            t("当前版本不支持", "Not supported in this version"),
            t("没有已验证的插件或客户端适配，无法把气泡/界面样式真正应用到目标 App。", "No verified plugin or client adaptation exists to apply bubbles/UI styles to the target app."),
            GlassTheme.Palette.warning
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(GlassTheme.Palette.success)
                Text(t("本地预览可直接使用", "Local preview is ready"))
                    .font(.subheadline.weight(.medium))
                Spacer()
                Text(scheme.channel.displayName.value(for: language))
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(actualState.tone)
                VStack(alignment: .leading, spacing: 2) {
                    Text(t("实际应用：", "Real application: ") + actualState.title)
                        .font(.caption.weight(.medium))
                    Text(actualState.detail)
                        .font(.caption2)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(12)
        .background(GlassTheme.Palette.card, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
