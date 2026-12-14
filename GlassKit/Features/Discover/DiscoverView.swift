import SwiftUI

/// Read-only editorial page: release notes, tutorials and compatibility
/// notices bundled with the app. There is no community backend, so nothing here
/// pretends to be live user content.
struct DiscoverView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var appVersion: String {
        let version = container.bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = container.bundle.infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(t("Apple 原生界面，局部 Liquid Glass。", "Apple-native UI with Liquid Glass where it matters."))
                            .font(.headline)
                        Text(t("除顶栏、底栏和悬浮操作外，页面全部使用系统列表、卡片和控件。",
                               "Apart from navigation bars and floating actions, every page uses system lists, cards and controls."))
                            .font(.footnote)
                            .foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text(t("GlassKit 设计原则", "Design principles"))
                }

                Section {
                    article(
                        title: t("1.0.4 · 局部 Liquid Glass", "1.0.4 · scoped Liquid Glass"),
                        body: t("顶栏与底栏交给系统渲染；普通页面恢复 Apple 原生列表和白色卡片。新增四板块导航、资源中心与证书管理。",
                               "Navigation and tab bars are system-rendered; normal pages are back to native lists and white cards. Four-section navigation, a resource hub and certificate management were added."),
                        symbol: "sparkles"
                    )
                    article(
                        title: t("版本 \(appVersion)", "Version \(appVersion)"),
                        body: t("Build 号随每次构建自动递增，便于爱思覆盖安装并保留数据。",
                               "The build number increases with every run so 爱思 can overwrite-install while keeping local data."),
                        symbol: "number"
                    )
                } header: {
                    Text(t("更新日志", "Changelog"))
                }

                Section {
                    article(
                        title: t("导入 IPA 并查看真实结构", "Import an IPA and inspect it"),
                        body: t("在美化页或签名中心选择 .ipa。GlassKit 会复制到沙盒并解析 Info.plist、描述文件、Mach-O 与签名状态，全程只读。",
                               "Choose an .ipa in Beauty or Signing. GlassKit copies it into the sandbox and reads Info.plist, the profile, Mach-O and signature state, read-only."),
                        symbol: "doc.zipper"
                    )
                    article(
                        title: t("用爱思签名安装", "Sign and install with 爱思"),
                        body: t("导出未签名 IPA 后，在爱思工具箱的 IPA 签名里用你的免费 Apple ID 重签。GlassKit 不接触密码，也不伪造签名。",
                               "After exporting the unsigned IPA, re-sign it with your free Apple ID in 爱思's IPA signing tool. GlassKit never touches the password and never fakes a signature."),
                        symbol: "signature"
                    )
                } header: {
                    Text(t("使用教程", "Tutorials"))
                }

                Section {
                    article(
                        title: t("微信 / QQ / 抖音", "WeChat / QQ / Douyin"),
                        body: t("主题只保存配置与预览。真实生效需要你自行提供且确认支持的插件；贴纸与图标替换属于重签名范围。",
                               "Themes store configuration and previews only. Real changes need a plugin you supply and trust; sticker and icon replacement belongs to re-signing."),
                        symbol: "exclamationmark.triangle"
                    )
                    article(
                        title: t("自定义 App", "Custom app"),
                        body: t("自定义目标没有经过验证的适配信息，GlassKit 只保存主题，不承诺任何客户端效果。",
                               "A custom target has no verified adaptation data. GlassKit stores the theme and promises no client-side effect."),
                        symbol: "app.dashed"
                    )
                } header: {
                    Text(t("适配公告", "Compatibility notices"))
                }

                Section {
                    Text(t("社区与云端资源尚未接入。当前所有内容随 App 本地提供，没有伪造的用户作品或下载数据。",
                           "Community and cloud resources are not connected yet. All content ships locally; there are no fabricated user works or download counts."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } header: {
                    Text(t("社区", "Community"))
                }
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(t("发现", "Discover"))
        }
    }

    private func article(title: String, body: String, symbol: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol)
                .font(.title3)
                .foregroundStyle(GlassTheme.Palette.accent)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(body)
                    .font(.caption)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 3)
    }
}
