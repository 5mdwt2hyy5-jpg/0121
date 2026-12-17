import SwiftUI

/// Theme production history: full saved configuration and live previews, not a
/// name plus a thumbnail. Tapping opens the editable theme again.
struct ThemeRecordsView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    let channel: SocialChannel?

    init(channel: SocialChannel? = nil) {
        self.channel = channel
    }

    private var language: AppLanguage { settings.language }
    private func t(_ zh: String, _ en: String) -> String {
        LocalizedText(zhHans: zh, en: en).value(for: language)
    }

    private var schemes: [BeautyScheme] {
        if let channel {
            return container.beautyModel.schemes(for: channel)
        }
        return container.beautyModel.allSchemes
    }

    var body: some View {
        List {
            if schemes.isEmpty {
                Section {
                    Text(t("还没有主题制作记录。", "No theme records yet."))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            } else {
                ForEach(schemes) { scheme in
                    Section {
                        ComponentPreviewView(scheme: scheme)
                            .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
                            .listRowBackground(Color.clear)
                        NavigationLink {
                            UserThemeDetailView(scheme: scheme)
                        } label: {
                            Label(t("重新打开并继续编辑", "Reopen and keep editing"), systemImage: "pencil")
                        }
                    } header: {
                        Text("\(scheme.trimmedName) · \(scheme.channel.displayName.value(for: language))")
                    }
                }
            }
        }
        .scrollContentBackground(.hidden)
        .background(ScreenBackground())
        .navigationTitle(t("主题制作记录", "Theme records"))
        .navigationBarTitleDisplayMode(.inline)
    }
}
