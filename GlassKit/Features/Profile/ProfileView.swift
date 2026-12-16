import SwiftUI

struct ProfileView: View {
    @Environment(AppContainer.self) private var container
    @Environment(AppSettings.self) private var settings

    private var l10n: L10n { settings.l10n }
    private var language: AppLanguage { settings.language }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        CertificatesView()
                    } label: {
                        HStack {
                            Label(l10n.t(.profileCertificates), systemImage: "checkmark.seal")
                            Spacer()
                            Text("\(container.certificateVault.records.count)")
                                .foregroundStyle(GlassTheme.Palette.textSecondary)
                        }
                    }
                } header: {
                    Text(l10n.t(.profileSigningSection))
                } footer: {
                    Text(l10n.t(.profileSigningNote))
                }

                Section {
                    NavigationLink {
                        SponsorView()
                    } label: {
                        Label(l10n.t(.profileSponsor), systemImage: "heart")
                    }

                    NavigationLink {
                        VersionHistoryView()
                    } label: {
                        Label(l10n.t(.profileVersionHistory), systemImage: "clock.arrow.circlepath")
                    }

                    NavigationLink {
                        AboutView()
                    } label: {
                        Label(l10n.t(.profileAbout), systemImage: "info.circle")
                    }

                    InfoRow(label: l10n.t(.profileAboutVersion), value: appVersion)
                } header: {
                    Text(l10n.t(.profileMoreSection))
                }

                Section {
                    Text(l10n.t(.profileLocalOnlyNote))
                        .font(.footnote)
                        .foregroundStyle(GlassTheme.Palette.textSecondary)
                }
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(l10n.t(.profileTitle))
        }
    }

    private var appVersion: String {
        let version = container.bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = container.bundle.infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }

}
