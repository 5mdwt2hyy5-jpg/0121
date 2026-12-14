import SwiftUI

/// Sponsorship is not connected to any payment provider yet. This page only
/// explains that, instead of showing a fake purchase button.
struct SponsorView: View {
    @Environment(AppSettings.self) private var settings

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    var body: some View {
        List {
            Section {
                Label(t("没有内购，也没有订阅", "No in-app purchase or subscription"), systemImage: "heart.slash")
                    .font(.headline)
                Text(t("GlassKit 当前完全离线，赞助渠道尚未接入。这里不会出现假的支付按钮或二维码。",
                       "GlassKit is fully offline and no sponsorship channel is connected. There is no fake payment button or QR code here."))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }

            Section {
                Text(t("如果以后接入赞助，会明确说明资金用途，并保持 App 功能不因赞助而受限。",
                       "If sponsorship is added later, its use will be stated clearly and app features will stay available without it."))
                    .font(.footnote)
                    .foregroundStyle(GlassTheme.Palette.textSecondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("赞助 GlassKit", "Sponsor GlassKit"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
