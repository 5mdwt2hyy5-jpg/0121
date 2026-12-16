import SwiftUI

struct LicensesView: View {
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                Text(t("本应用没有打包第三方图片、动漫角色、主题商店素材或商业字体。",
                       "This app does not bundle third-party images, anime characters, theme-store assets or commercial fonts."))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            } header: {
                Text(t("素材与主题", "Assets and themes"))
            }

            Section {
                ForEach([
                    ("Apple SwiftUI", "System UI framework"),
                    ("Apple Vision", "On-device subject extraction"),
                    ("Apple Core Image", "Local image processing"),
                    ("Apple Image Playground", "Optional system AI generation (iOS 18.2+, supported devices)"),
                    ("ZIPFoundation / internal ZIP", "Local IPA/theme archive handling; see source")
                ], id: \.0) { item in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.0).font(.subheadline)
                        Text(item.1).font(.caption).foregroundStyle(GlassTheme.Palette.textSecondary)
                    }
                }
            } header: {
                Text(t("系统框架", "System frameworks"))
            } footer: {
                Text(t("应用内没有插件运行时，也没有伪造签名或企业证书。", "There is no plugin runtime and no forged signature or enterprise certificate."))
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("开源许可", "Licenses"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
