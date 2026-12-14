import SwiftUI

/// Plain-language explanation of certificates, profiles and permissions. It is
/// deliberately explicit about what a certificate can and cannot grant.
struct PermissionGuideView: View {
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                row(t("目标 App 的 IPA", "Target app IPA"),
                    t("必须是你要修改的那个 App 的安装包，Bundle ID 要对应。", "It must be the IPA of the app you want to change, with the matching bundle ID."))
                row(t("签名证书", "Signing certificate"),
                    t("用于重签处理后的 IPA。个人免费 Apple ID 只能在爱思中选择使用，不需要导出成文件。", "Used to re-sign the processed IPA. A free Apple ID can be chosen inside 爱思; no file export is required."))
                row(t("描述文件", "Provisioning profile"),
                    t("必须覆盖目标 App 的 Bundle ID，并且与证书的 Team 一致。", "It must cover the target app's bundle ID and match the certificate's team."))
                row(t("主题图片", "Theme images"),
                    t("当前处理只替换 PNG/JPEG 图片；没有图片时只能保存配置和预览。", "Only PNG/JPEG images are replaced today; without images you can only save and preview the configuration."))
            } header: {
                Text(t("需要准备的文件", "Files you need"))
            }

            Section {
                Text(t("图片替换不需要 App Groups，也不需要额外的 Entitlements。", "Image replacement needs no App Groups and no extra entitlements."))
                Text(t("App Groups、Entitlements 只能由目标 App 自己和它的合法描述文件提供。导入证书、导入描述文件都不会让你自动获得目标 App 的权限。", "App Groups and entitlements come only from the target app and its legitimate profile. Importing a certificate or profile never grants you the target app's permissions."))
                Text(t("不能伪造、绕过或从其他 App 借用这些权限。", "These permissions cannot be forged, bypassed or borrowed from another app."))
            } header: {
                Text(t("需要的权限", "Permissions"))
            }

            Section {
                Text(t("免费 Apple ID 只能为你能注册的 App ID 创建描述文件，不能为微信、QQ、抖音等他人的 Bundle ID 创建描述文件。", "A free Apple ID can only create profiles for App IDs you can register; it cannot create one for another vendor's bundle ID such as WeChat, QQ or Douyin."))
                Text(t("付费开发者账号也不能获得他人 App 的 App Groups 或 Entitlements；修改他人客户端可能违反其使用条款。", "A paid developer account also does not grant another app's App Groups or entitlements; modifying someone else's client may violate its terms."))
                Text(t("爱思签名可以给 IPA 重签并安装，但不能替你修改主题，也不能授予目标 App 的权限。如果描述文件不覆盖该 Bundle ID，签名会失败，或被迫修改 Bundle ID（可能导致无法登录、插件失效或无法覆盖安装）。", "爱思 can re-sign and install an IPA, but it cannot change the theme or grant the target app's permissions. If the profile does not cover that bundle ID, signing fails or the bundle ID must change, which may break login, plugins or overwrite installation."))
            } header: {
                Text(t("签名与账号的限制", "Signing and account limits"))
            }

            Section {
                Text(t("iOS 不允许一个 App 安装另一个 App。导入后可以分析、替换图片、重新打包并导出；安装必须由爱思等系统工具完成。", "iOS does not allow one app to install another. You can import, analyse, replace images, repack and export; installation must be done by 爱思 or another system tool."))
                Text(t("当前支持：只替换图片资源。颜色、聊天气泡、字体和布局的客户端修改还没有可用实现。", "Currently supported: image resources only. Client-side colours, chat bubbles, fonts and layout have no usable implementation yet."))
            } header: {
                Text(t("应用与安装", "Applying and installing"))
            } footer: {
                Text(t("不提供免签安装，不绕过签名、沙盒或系统权限保护。", "No unsigned install, and no bypassing of signing, sandboxing or system permission checks."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("证书与权限说明", "Certificates & permissions"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func row(_ title: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.subheadline.weight(.medium))
            Text(detail)
                .font(.caption)
                .foregroundStyle(GlassTheme.Palette.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 2)
    }
}
