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
                    RiskNoticeBanner(text: l10n.t(.riskBanner))
                }
                appearanceSection
                policySection
                dataSection
                aboutSection
            }
            .scrollContentBackground(.hidden)
            .background(ScreenBackground())
            .navigationTitle(l10n.t(.profileTitle))
        }
    }

    private var appearanceSection: some View {
        Section {
            Picker(selection: appearanceBinding) {
                ForEach(AppAppearance.allCases) { appearance in
                    Text(appearance.localizedTitle.value(for: language)).tag(appearance)
                }
            } label: {
                Text(l10n.t(.profileAppearance))
            }
        } header: {
            Text(l10n.t(.profileAppearance))
        }
    }

    private var policySection: some View {
        Section {
            InfoRow(
                label: l10n.t(.profilePluginsPolicySection),
                value: l10n.t(.profilePolicyLocalOnly)
            )
        } footer: {
            Text(l10n.t(.profileLocalOnlyNote))
        }
    }

    private var dataSection: some View {
        Section {
            NavigationLink {
                LocalDataView()
            } label: {
                Label(l10n.t(.profileDataFiles), systemImage: "folder")
            }
            NavigationLink {
                BackupView()
            } label: {
                Label(l10n.t(.profileBackup), systemImage: "externaldrive")
            }
            NavigationLink {
                ActivityLogView()
            } label: {
                Label(l10n.t(.profileActivity), systemImage: "clock.arrow.circlepath")
            }

        } header: {
            Text(l10n.t(.profileDataSection))
        }
    }

    private var aboutSection: some View {
        Section {
            NavigationLink {
                AboutView()
            } label: {
                Label(l10n.t(.profileAbout), systemImage: "info.circle")
            }
            InfoRow(label: l10n.t(.profileAboutVersion), value: appVersion)
        }
    }

    private var appVersion: String {
        let version = container.bundle.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—"
        let build = container.bundle.infoDictionary?["CFBundleVersion"] as? String ?? "—"
        return "\(version) (\(build))"
    }

    private var appearanceBinding: Binding<AppAppearance> {
        Binding(
            get: { settings.appearance },
            set: { newValue in
                settings.setAppearance(newValue)
                container.auditLog.record(.settingsChanged, subject: l10n.t(.profileAppearance))
            }
        )
    }


}
