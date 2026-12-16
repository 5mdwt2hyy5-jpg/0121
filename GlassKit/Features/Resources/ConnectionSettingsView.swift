import SwiftUI

/// Dedicated connection/signing settings page linked from the bottom of the
/// app workspace. Unsigned editing/export does not require any item here.
struct ConnectionSettingsView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings
    let channel: SocialChannel

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var signingSummary: SigningEnvironmentSummary {
        container.signingInspector.inspect()
    }

    var body: some View {
        List {
            Section {
                LabeledContent(t("签名状态", "Signing status"), value: signingSummary.kind.title.value(for: language))
                NavigationLink {
                    SigningView(embedsInNavigationStack: false)
                } label: {
                    Label(t("签名环境与权限检测", "Signing environment & permissions"), systemImage: "signature")
                }
                NavigationLink {
                    CertificatesView()
                } label: {
                    Label(t("证书与描述文件", "Certificates & profiles"), systemImage: "checkmark.seal")
                }
            } header: {
                Text(t("连接与签名", "Connection & signing"))
            } footer: {
                Text(t("未签名 IPA 的导入、编辑、修改和导出不需要这里的证书；签名只影响单独签名步骤。",
                       "Importing, editing, modifying and exporting an unsigned IPA do not need certificates here; signing only affects the separate signing step."))
            }

            Section {
                NavigationLink {
                    BackupView()
                } label: {
                    Label(t("原始设置与备份", "Original settings & backup"), systemImage: "externaldrive")
                }
                NavigationLink {
                    LicensesView()
                } label: {
                    Label(t("开源许可", "Open-source licenses"), systemImage: "doc.text")
                }
            } header: {
                Text(t("其他", "Other"))
            }

            if channel == .qq {
                Section {
                    Text(t("iOS 沙盒不允许本应用直接读取或指定 QQ 的数据目录；只能处理你明确导入的 IPA 文件。",
                           "The iOS sandbox does not allow this app to read or designate QQ's data folder; only an explicitly imported IPA can be processed."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                } header: {
                    Text(t("QQ 数据目录", "QQ data folder"))
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(t("连接与设置", "Connection & settings"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
