import SwiftUI

/// Explains how an IPA reaches a device. The app can import, analyse, replace
/// images and export, but iOS does not let one app install another.
struct InstallGuideView: View {
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                Text(t("iOS 不允许一个 App 直接在系统里安装另一个 IPA，普通应用也没有这样的权限。需要先由 Apple 认可的签名方式重签，再由系统安装入口完成。",
                       "iOS does not let an app install another IPA by itself, and a normal app has no such permission. The IPA must be signed through an Apple-recognised method and then installed by a system install path."))
                Text(t("本应用不提供免签安装，不伪造企业证书，也不绕过签名验证。", "This app offers no unsigned install, no forged enterprise certificate and no bypass of signature validation."))
            } header: {
                Text(t("为什么不能直接安装", "Why direct install is not available"))
            }

            Section {
                step(1, t("在美化或资源页导入 IPA，等待分析完成。", "Import the IPA in Beauty or Resources and wait for analysis."))
                step(2, t("需要时在“处理 IPA”中替换图片并导出处理后的文件。", "If needed, replace images in Process IPA and export the result."))
                step(3, t("把导出的 IPA 保存到“文件”或电脑。", "Save the exported IPA to Files or a computer."))
                step(4, t("用爱思助手 → 工具箱 → IPA 签名，选择该 IPA，使用已保存的 Apple ID 重签。", "In 爱思 → Toolbox → IPA signing, select the IPA and re-sign with your saved Apple ID."))
                step(5, t("签名成功后安装；首次打开若提示未信任，到“设置 → 通用 → VPN 与设备管理”信任，并在 iOS 16 及以上打开开发者模式。", "Install after signing. If untrusted, trust it in Settings → General → VPN & Device Management, and enable Developer Mode on iOS 16+."))
            } header: {
                Text(t("正确安装步骤", "Install steps"))
            } footer: {
                Text(t("免费 Apple ID 的签名通常 7 天有效；到期后重新签名并覆盖安装，不要卸载，以免丢失本地数据。",
                       "Free Apple ID signatures usually last 7 days; re-sign and overwrite-install to keep local data."))
            }

            Section {
                Text(t("如果签名的是微信、QQ 或抖音，描述文件必须覆盖它原本的 Bundle ID。免费 Apple ID 不能为别人的 Bundle ID 创建描述文件；使用不匹配的描述文件会签名失败，或需要修改 Bundle ID，可能导致无法登录、插件失效或无法覆盖安装。",
                       "For WeChat, QQ or Douyin, the profile must cover the original bundle ID. A free Apple ID cannot create a profile for another vendor's bundle ID; a mismatch fails signing or requires changing the bundle ID, which may break login, plugins or overwrite installation."))
                Text(t("导入证书或描述文件不会获得目标 App 的 App Groups 或 Entitlements。", "Importing a certificate or profile never grants the target app's App Groups or entitlements."))
            } header: {
                Text(t("签名时可能遇到的问题", "Signing pitfalls"))
            }

            Section {
                Text(t("本应用可以：导入 IPA、只读分析、替换白名单图片、重新打包、导出文件。", "This app can: import, analyse read-only, replace whitelisted images, repack and export."))
                Text(t("本应用不能：签名、安装 IPA、修改客户端颜色/气泡/字体、替换 Assets.car。", "This app cannot: sign, install an IPA, change client colours/bubbles/fonts, or replace Assets.car."))
            } header: {
                Text(t("本应用的能力", "What this app can do"))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("IPA 安装说明", "IPA installation"))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(number)")
                .font(.caption.weight(.semibold))
                .foregroundStyle(GlassTheme.Palette.accent)
                .frame(width: 22, height: 22)
                .background(GlassTheme.Palette.accent.opacity(0.12), in: Circle())
            Text(text)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 2)
    }
}
